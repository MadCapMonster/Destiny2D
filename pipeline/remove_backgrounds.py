#!/usr/bin/env python3
"""Conservative near-white border flood-fill, preserving enclosed white areas."""
import argparse, csv, shutil, sys
from collections import deque
from datetime import datetime
from pathlib import Path
from PIL import Image

def process(src, threshold):
    with Image.open(src) as opened:
        img = opened.convert('RGBA')
    w,h=img.size
    px=img.load()
    visited=bytearray(w*h)
    q=deque()
    def eligible(x,y):
        r,g,b,a=px[x,y]
        return a>0 and min(r,g,b)>=threshold and max(r,g,b)-min(r,g,b)<=35
    def add(x,y):
        k=y*w+x
        if not visited[k] and eligible(x,y):
            visited[k]=1;q.append((x,y))
    for x in range(w): add(x,0);add(x,h-1)
    for y in range(h): add(0,y);add(w-1,y)
    removed=0
    while q:
        x,y=q.popleft();r,g,b,a=px[x,y];px[x,y]=(r,g,b,0);removed+=1
        if x: add(x-1,y)
        if x+1<w: add(x+1,y)
        if y: add(x,y-1)
        if y+1<h: add(x,y+1)
    return img,removed

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--root',required=True)
    ap.add_argument('--threshold',type=int,default=242)
    ap.add_argument('--apply',action='store_true')
    args=ap.parse_args()
    if not 0<=args.threshold<=255: ap.error('threshold must be 0..255')
    root=Path(args.root).resolve()
    if not root.is_dir(): ap.error(f'folder not found: {root}')
    files=sorted(p for p in root.rglob('*.png') if p.is_file())
    backup=root.parent/('source_sheets_backup_'+datetime.now().strftime('%Y%m%d_%H%M%S')) if args.apply else None
    records=[]
    for path in files:
        relative=path.relative_to(root)
        try:
            image,removed=process(path,args.threshold)
            status='unchanged'
            if removed:
                status='preview-only'
                if args.apply:
                    dest=backup/relative
                    dest.parent.mkdir(parents=True,exist_ok=True)
                    shutil.copy2(path,dest)
                    temp=path.with_name(path.stem+'.bg_tmp.png')
                    try:
                        image.save(temp,'PNG')
                        temp.replace(path)
                    finally:
                        temp.unlink(missing_ok=True)
                    status='updated'
            print(f'{status:12} {relative} ({removed} pixels)')
            records.append([str(relative),status,removed,''])
        except Exception as exc:
            print(f'ERROR {relative}: {exc}',file=sys.stderr)
            records.append([str(relative),'ERROR',0,str(exc)])
    report=root.parent/('background_report_'+datetime.now().strftime('%Y%m%d_%H%M%S')+'.csv')
    with report.open('w',newline='',encoding='utf-8-sig') as f:
        writer=csv.writer(f);writer.writerow(['file','status','pixels_removed','error']);writer.writerows(records)
    print(f'Files scanned: {len(files)} | report: {report}')
    if backup: print(f'Originals backed up to: {backup}')
    return 1 if any(r[1]=='ERROR' for r in records) else 0
if __name__=='__main__':sys.exit(main())
