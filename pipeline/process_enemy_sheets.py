#!/usr/bin/env python3
"""Conservative, repeatable background removal and grid extraction for illustrated sheets.
Source images are never modified. Generated frames REQUIRE visual QA.
"""
import argparse
import json
import math
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw


def remove_border_background(img, threshold):
    """Remove near-white pixels connected to cell edges; leave enclosed whites alone.
    Uses RGB distance from pure white, plus original alpha. Not semantic matting.
    """
    im = img.convert('RGBA')
    w, h = im.size
    px = im.load()
    seen = bytearray(w * h)
    queue = deque()
    def candidate(x,y):
        r,g,b,a=px[x,y]
        return a < 10 or (255-r <= threshold and 255-g <= threshold and 255-b <= threshold)
    def add(x,y):
        i=y*w+x
        if not seen[i] and candidate(x,y):
            seen[i]=1
            queue.append((x,y))
    for x in range(w):
        add(x,0);add(x,h-1)
    for y in range(h):
        add(0,y);add(w-1,y)
    while queue:
        x,y=queue.popleft()
        px[x,y]=(0,0,0,0)
        if x: add(x-1,y)
        if x+1<w: add(x+1,y)
        if y: add(x,y-1)
        if y+1<h: add(x,y+1)
    return im


def extract(img, cell, size, threshold):
    part=img.crop(cell)
    clean=remove_border_background(part,threshold)
    bbox=clean.getchannel('A').getbbox()
    result=Image.new('RGBA',tuple(size),(0,0,0,0))
    if not bbox:
        return result, 'empty frame'
    sprite=clean.crop(bbox)
    scale=min(1.0,(size[0]-4)/sprite.width,(size[1]-4)/sprite.height)
    if scale<1:
        sprite=sprite.resize((max(1,round(sprite.width*scale)),max(1,round(sprite.height*scale))),Image.Resampling.LANCZOS)
    x=(size[0]-sprite.width)//2
    y=size[1]-sprite.height-2
    result.alpha_composite(sprite,(x,y))
    return result, None


def create_tres(output,frames,project,fps):
    paths=[p for group in frames.values() for p in group]
    lines=[f'[gd_resource type="SpriteFrames" load_steps={len(paths)+1} format=3]','']
    ids={}
    for i,path in enumerate(paths,1):
        key=f't{i}';ids[path]=key
        rel=path.relative_to(project).as_posix()
        lines.append(f'[ext_resource type="Texture2D" path="res://{rel}" id="{key}"]')
    lines+=['','[resource]','animations = [']
    entries=[]
    for name,group in frames.items():
        f=', '.join('{"duration": 1.0, "texture": ExtResource("'+ids[path]+'")}' for path in group)
        loop='false' if name in ('death','hit','attack','blast','melee') else 'true'
        entries.append('{"frames": ['+f+'], "loop": '+loop+', "name": &"'+name+'", "speed": '+str(float(fps))+'}')
    lines.append(',\n'.join(entries));lines.append(']')
    output.write_text('\n'.join(lines)+'\n',encoding='utf-8')


def process_sheet(source,output,project,profile,preview_only):
    img=Image.open(source).convert('RGBA')
    width,height=img.size
    columns=int(profile['columns']);rows=int(profile['rows'])
    left=float(profile['left'])*width;right=float(profile['right'])*width
    top=float(profile['top'])*height;bottom=float(profile['bottom'])*height
    cw=(right-left)/columns;ch=(bottom-top)/rows
    inset=float(profile['cell_inset']);threshold=int(profile['background_threshold'])
    size=profile['frame_size'];animations=profile['animations']
    if len(animations)!=rows: raise ValueError('animations list must match rows')
    output.mkdir(parents=True,exist_ok=True)
    qa=Image.new('RGB',(columns*size[0],rows*(size[1]+20)),(65,65,65))
    draw=ImageDraw.Draw(qa)
    frames={};issues=[]
    for row,anim in enumerate(animations):
        group=[]
        for col in range(columns):
            x0=round(left+col*cw+cw*inset);x1=round(left+(col+1)*cw-cw*inset)
            y0=round(top+row*ch+ch*inset);y1=round(top+(row+1)*ch-ch*inset)
            frame,issue=extract(img,(x0,y0,x1,y1),size,threshold)
            if issue: issues.append(f'{anim}/{col:03d}: {issue}')
            framepath=output/anim/f'{col:03d}.png'
            if not preview_only:
                framepath.parent.mkdir(parents=True,exist_ok=True)
                frame.save(framepath)
            group.append(framepath)
            x=col*size[0];y=row*(size[1]+20)
            qa.paste(frame,(x,y),frame)
            draw.text((x+2,y+size[1]+2),f'{anim}:{col}',fill='white')
        frames[anim]=group
    review=output/'review.png'
    qa.save(review)
    if not preview_only:
        create_tres(output/'sprite_frames.tres',frames,project,profile['fps'])
    return {'source_size':[width,height], 'animations':{k:len(v) for k,v in frames.items()},'issues':issues,'review':str(review)}


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--project',required=True,type=Path)
    ap.add_argument('--profiles',required=True,type=Path)
    ap.add_argument('--faction',default='all')
    ap.add_argument('--preview-only',action='store_true')
    args=ap.parse_args()
    config=json.loads(args.profiles.read_text(encoding='utf-8'))
    root=args.project.resolve();out=root/'assets'/'processed'/'enemies'
    out.mkdir(parents=True,exist_ok=True)
    report={'warning':'Grid layouts and animation labels are provisional. Review each preview before use.', 'results':{}}
    failures=0
    factions=config['factions'] if args.faction=='all' else {args.faction:config['factions'][args.faction]}
    for faction,names in factions.items():
        for name in names:
            key=f'{faction}/{name}'
            src=root/'assets'/'source_sheets'/faction/f'{name}.png'
            if not src.exists():
                print(f'SKIP missing {src}')
                report['results'][key]={'status':'missing'}
                continue
            profile=dict(config['defaults']);profile.update(config.get('overrides',{}).get(key,{}))
            try:
                result=process_sheet(src,out/faction/name,root,profile,args.preview_only)
                report['results'][key]={'status':'processed',**result}
                print(f'OK {key}: {sum(result["animations"].values())} frames; {len(result["issues"])} warnings')
            except Exception as exc:
                failures+=1
                report['results'][key]={'status':'error','message':str(exc)}
                print(f'ERROR {key}: {exc}')
    (out/'report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print('Report:',out/'report.json')
    return 1 if failures else 0

if __name__=='__main__':
    raise SystemExit(main())
