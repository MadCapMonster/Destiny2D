#!/usr/bin/env python3
"""Extract disconnected atlas objects; non-destructive, conservative, QA required."""
import argparse,csv,json,sys
from collections import deque
from pathlib import Path
from PIL import Image,ImageDraw

def clean(img, threshold):
    im=img.convert('RGBA'); w,h=im.size; px=im.load(); seen=bytearray(w*h); q=deque()
    def add(x,y):
        k=y*w+x
        if seen[k]:return
        r,g,b,a=px[x,y]
        if a and min(r,g,b)>=threshold and max(r,g,b)-min(r,g,b)<=35:
            seen[k]=1;q.append((x,y))
    for x in range(w):add(x,0);add(x,h-1)
    for y in range(h):add(0,y);add(w-1,y)
    while q:
        x,y=q.popleft();r,g,b,a=px[x,y];px[x,y]=(r,g,b,0)
        if x:add(x-1,y)
        if x+1<w:add(x+1,y)
        if y:add(x,y-1)
        if y+1<h:add(x,y+1)
    return im

def components(im,min_area):
    w,h=im.size; alpha=im.getchannel('A'); a=alpha.load();seen=bytearray(w*h);result=[]
    for y in range(h):
        for x in range(w):
            k=y*w+x
            if seen[k] or a[x,y]<16:continue
            q=[(x,y)];seen[k]=1;count=0;x0=x1=x;y0=y1=y
            while q:
                cx,cy=q.pop();count+=1;x0=min(x0,cx);x1=max(x1,cx);y0=min(y0,cy);y1=max(y1,cy)
                for nx,ny in ((cx-1,cy),(cx+1,cy),(cx,cy-1),(cx,cy+1)):
                    if 0<=nx<w and 0<=ny<h:
                        nk=ny*w+nx
                        if not seen[nk] and a[nx,ny]>=16:
                            seen[nk]=1;q.append((nx,ny))
            if count>=min_area:result.append((x0,y0,x1+1,y1+1,count))
    return sorted(result,key=lambda b:(b[1]//40,b[0]))

def main():
    p=argparse.ArgumentParser();p.add_argument('--project',required=True);p.add_argument('--threshold',type=int,default=242);p.add_argument('--min-area',type=int,default=150);p.add_argument('--padding',type=int,default=2);p.add_argument('--preview-only',action='store_true');args=p.parse_args()
    root=Path(args.project);out=root/'assets'/'processed';rows=[];errors=0
    for domain in ('environments','interactables'):
        base=root/'assets'/domain
        if not base.exists():print('Missing (skipped):',base);continue
        sources=sorted(p for p in base.rglob('*.png') if p.is_file())
        for source in sources:
            relative=source.relative_to(base)
            target=out/domain/relative.with_suffix('');target.mkdir(parents=True,exist_ok=True)
            try:
                original=Image.open(source).convert('RGBA');im=clean(original,args.threshold)
                boxes=components(im,args.min_area)
                review=original.copy();d=ImageDraw.Draw(review)
                for idx,(x0,y0,x1,y1,n) in enumerate(boxes,1):
                    d.rectangle((x0,y0,x1-1,y1-1),outline='#FF00FF',width=2)
                    d.text((x0,y0),str(idx),fill='#FF00FF')
                    if not args.preview_only:
                        pad=args.padding
                        crop=im.crop((max(0,x0-pad),max(0,y0-pad),min(im.width,x1+pad),min(im.height,y1+pad)))
                        crop.save(target/f'object_{idx:03}.png')
                review.save(target/'review_boxes.png')
                if not args.preview_only: im.save(target/'cleaned_atlas.png')
                rows.append({'source':str(relative),'domain':domain,'objects':len(boxes),'warning':'Check merged/touching objects and background halos manually'})
                print(f'{domain}/{relative}: {len(boxes)} objects')
            except Exception as e:
                errors+=1;print(f'ERROR {source}: {e}',file=sys.stderr);rows.append({'source':str(relative),'domain':domain,'objects':0,'warning':str(e)})
    report=out/'atlas_extraction_report.json';report.parent.mkdir(parents=True,exist_ok=True);report.write_text(json.dumps(rows,indent=2),encoding='utf-8')
    print('Report:',report)
    return 1 if errors else 0
if __name__=='__main__':sys.exit(main())
