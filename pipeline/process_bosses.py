#!/usr/bin/env python3
"""Boss sheet extractor: estimated 4x6 grid, review required."""
import argparse,json,sys
from collections import deque
from pathlib import Path
from PIL import Image,ImageDraw
NAMES=['idle','move','primary_attack','special_attack','hit','death']

def transparent_bg(im,threshold):
 im=im.convert('RGBA');w,h=im.size;pix=im.load();seen=bytearray(w*h);q=deque()
 def add(x,y):
  k=y*w+x
  if seen[k]:return
  r,g,b,a=pix[x,y]
  if a and min(r,g,b)>=threshold and max(r,g,b)-min(r,g,b)<=30:
   seen[k]=1;q.append((x,y))
 for x in range(w):add(x,0);add(x,h-1)
 for y in range(h):add(0,y);add(w-1,y)
 while q:
  x,y=q.popleft();r,g,b,a=pix[x,y];pix[x,y]=(r,g,b,0)
  if x:add(x-1,y)
  if x+1<w:add(x+1,y)
  if y:add(x,y-1)
  if y+1<h:add(x,y+1)
 return im

def write_tres(faction,output):
 # Use external PNG textures and AtlasTexture-free SpriteFrames.
 paths=[];sections=[];ids={};n=1
 for anim in NAMES:
  for i in range(4):
   p=f'{anim}/{i:02}.png';ids[(anim,i)]=str(n)
   paths.append(f'[ext_resource type="Texture2D" path="res://assets/processed/bosses/{faction}/{p}" id="{n}"]');n+=1
 for anim in NAMES:
  refs=', '.join('ExtResource("'+ids[(anim,i)]+'")' for i in range(4))
  sections.append(f'{{"frames": [{refs}], "loop": {"true" if anim in ("idle","move") else "false"}, "name": &"{anim}", "speed": 8.0}}')
 text='[gd_resource type="SpriteFrames" load_steps='+str(n)+' format=3]\n\n'+'\n'.join(paths)+'\n\n[resource]\nanimations = [\n'+',\n'.join(sections)+'\n]\n'
 (output/'boss_animations.tres').write_text(text,encoding='utf-8')

def main():
 p=argparse.ArgumentParser();p.add_argument('--project',required=True);p.add_argument('--threshold',type=int,default=242);p.add_argument('--preview-only',action='store_true');args=p.parse_args()
 root=Path(args.project);results=[];errors=0
 for faction in ('fallen','hive','vex','cabal','taken'):
  src=root/'assets'/'source_sheets'/faction/'boss.png'
  if not src.exists():print('MISSING:',src);results.append({'faction':faction,'status':'missing'});continue
  out=root/'assets'/'processed'/'bosses'/faction;out.mkdir(parents=True,exist_ok=True)
  try:
   with Image.open(src) as image: sheet=image.convert('RGBA')
   w,h=sheet.size;preview=sheet.copy();draw=ImageDraw.Draw(preview)
   for row,anim in enumerate(NAMES):
    for col in range(4):
     x0=round(col*w/4);x1=round((col+1)*w/4);y0=round(row*h/6);y1=round((row+1)*h/6)
     draw.rectangle((x0,y0,x1-1,y1-1),outline='#FF00FF',width=3)
     if not args.preview_only:
      frame=transparent_bg(sheet.crop((x0,y0,x1,y1)),args.threshold)
      dest=out/anim;dest.mkdir(parents=True,exist_ok=True);frame.save(dest/f'{col:02}.png')
   preview.save(out/'review_grid.png')
   if not args.preview_only:write_tres(faction,out)
   print(f'{faction}: 24 estimated frames; preview: {out / "review_grid.png"}')
   results.append({'faction':faction,'status':'preview' if args.preview_only else 'extracted','frames':24})
  except Exception as e:
   errors+=1;print(f'ERROR {faction}: {e}',file=sys.stderr);results.append({'faction':faction,'status':'error','message':str(e)})
 report=root/'assets'/'processed'/'bosses'/'report.json';report.parent.mkdir(parents=True,exist_ok=True);report.write_text(json.dumps(results,indent=2),encoding='utf-8')
 return 1 if errors else 0
if __name__=='__main__':sys.exit(main())
