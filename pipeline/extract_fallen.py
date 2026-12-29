#!/usr/bin/env python3
"""Extract alpha sprites from illustrated sheets into frames, Godot SpriteFrames and QA reports.
No background removal; never edits source files. Configurable normalized crop boundaries.
"""
import argparse, json, math, sys, hashlib
from pathlib import Path
from PIL import Image, ImageOps, ImageDraw

def bounds_to_pixels(rect, width, height):
    return (max(0,round(rect[0]*width)),max(0,round(rect[1]*height)),
            min(width,round(rect[2]*width)),min(height,round(rect[3]*height)))

def crop_frame(img, x0,y0,x1,y1, size, alpha_threshold):
    cell = img.crop((x0,y0,x1,y1))
    alpha = cell.getchannel('A').point(lambda p: 255 if p > alpha_threshold else 0)
    bbox = alpha.getbbox()
    if bbox is None:
        return Image.new('RGBA', size, (0,0,0,0)), 'empty'
    sprite = cell.crop(bbox)
    # Preserve proportions; never upscale (avoid inventing pixel detail).
    factor = min(1.0, (size[0]-4)/sprite.width, (size[1]-4)/sprite.height)
    dims = (max(1,round(sprite.width*factor)),max(1,round(sprite.height*factor)))
    if dims != sprite.size:
        sprite = sprite.resize(dims, Image.Resampling.LANCZOS)
    out = Image.new('RGBA', size, (0,0,0,0))
    out.alpha_composite(sprite, ((size[0]-sprite.width)//2, size[1]-sprite.height-2))
    return out, None

def generate_tres(name, animations, output_dir, project):
    textures=[]; lines=[]
    for anim, paths in animations.items():
        for path in paths:
            rel=path.relative_to(project).as_posix()
            textures.append((anim,path,f'res://{rel}'))
    lines.append(f'[gd_resource type="SpriteFrames" load_steps={len(textures)+1} format=3]')
    lines.append('')
    ids={}
    for idx, (anim,path,res) in enumerate(textures,1):
        key=f't{idx}'
        ids[str(path)]=key
        lines.append(f'[ext_resource type="Texture2D" path="{res}" id="{key}"]')
    lines.append('')
    entries=[]
    for anim, paths in animations.items():
        frames=', '.join('{"duration": 1.0, "texture": ExtResource("'+ids[str(p)]+'")}' for p in paths)
        loop='false' if anim in ('death','hit','shoot','melee','dash','charge') else 'true'
        entries.append('{"frames": ['+frames+'], "loop": '+loop+', "name": &"'+anim+'", "speed": 8.0}')
    lines.append('[resource]')
    lines.append('animations = ['+',\n'.join(entries)+']')
    dest=output_dir/(name+'_sprite_frames.tres')
    dest.write_text('\n'.join(lines)+'\n',encoding='utf-8')
    return dest

def main():
    p=argparse.ArgumentParser()
    for arg in ('source','output','project','profiles'): p.add_argument('--'+arg,required=True,type=Path)
    p.add_argument('--force',action='store_true')
    a=p.parse_args()
    cfg=json.loads(a.profiles.read_text(encoding='utf-8'))
    a.output.mkdir(parents=True,exist_ok=True)
    review=a.output/'review';review.mkdir(exist_ok=True)
    report={'source':str(a.source),'output':str(a.output),'results':{},'warnings':[]}
    any_failure=False
    for name,profile in cfg['enemies'].items():
        src=a.source/(name+'.png')
        if not src.exists():
            report['warnings'].append(f'{name}: source missing')
            print('MISSING',src);any_failure=True;continue
        try:
            img=Image.open(src).convert('RGBA')
            w,h=img.size
            # Reject opaque white-background sheets: no alpha-based segmentation possible.
            if img.getextrema()[3][0] == 255:
                raise ValueError('Image is fully opaque; provide a transparent PNG (alpha channel)')
            target=tuple(profile['size']); outdir=a.output/name
            outdir.mkdir(exist_ok=True)
            extracted={};issues=[];all_frames=[]
            for anim,(row,count) in profile['animations'].items():
                y0,y1=profile['rows'][row]
                override=profile.get('row_override',{}).get(anim)
                if override:
                    left,right=cfg['common']['bottom_row_split']['left' if override=='bottom_left' else 'right']
                    cols=4
                else:
                    left,right=cfg['common']['left'],cfg['common']['right']
                    cols=cfg['common']['columns']
                animdir=outdir/anim;animdir.mkdir(exist_ok=True)
                paths=[]
                for i in range(count):
                    cellw=(right-left)/cols
                    margin=cfg['common']['inner_margin']*cellw
                    rect=(left+i*cellw+margin,y0+0.015*(y1-y0),left+(i+1)*cellw-margin,y1-0.015*(y1-y0))
                    px=bounds_to_pixels(rect,w,h)
                    frame,err=crop_frame(img,*px,target,cfg['common']['alpha_threshold'])
                    dest=animdir/f'{i:03d}.png'
                    frame.save(dest)
                    paths.append(dest);all_frames.append((anim,i,frame))
                    if err: issues.append(f'{anim}/{i:03d}: {err}')
                extracted[anim]=paths
            tres=generate_tres(name,extracted,outdir,a.project)
            # QA contact sheet with original extracted frames, not a new designed background.
            cols=8; cell_w=max(target[0],60);cell_h=target[1]+20
            rows=math.ceil(len(all_frames)/cols)
            preview=Image.new('RGBA',(cols*cell_w,rows*cell_h),(80,80,80,255))
            draw=ImageDraw.Draw(preview)
            for idx,(anim,i,frame) in enumerate(all_frames):
                x=(idx%cols)*cell_w;y=(idx//cols)*cell_h
                preview.alpha_composite(frame,(x+(cell_w-target[0])//2,y))
                draw.text((x+2,y+target[1]+2),f'{anim}:{i}',fill='white')
            preview.convert('RGB').save(review/f'{name}_review.png')
            report['results'][name]={'source_dimensions':[w,h],'frames':len(all_frames),'animations':{k:len(v) for k,v in extracted.items()},'issues':issues,'spriteframes':str(tres)}
            print(f'OK {name}: {len(all_frames)} frames; {len(issues)} warnings')
        except Exception as exc:
            report['results'][name]={'error':str(exc)};any_failure=True
            print(f'ERROR {name}: {exc}',file=sys.stderr)
    (a.output/'report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print('Report:',a.output/'report.json')
    return 1 if any_failure else 0
if __name__=='__main__':sys.exit(main())
