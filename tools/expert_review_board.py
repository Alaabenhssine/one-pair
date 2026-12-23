"""Native room-capture contact sheets and a readable authoring manifest."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import csv
from campaign_expert_rooms import build
from campaign_expert_compiler import build as compose
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT.parent.parent/'work/expert-design'
rooms=build();compose()
with (ROOT/'EXPERT-ROOMS-v63.csv').open('w',encoding='utf-8-sig',newline='')as f:
    w=csv.writer(f);w.writerow(['Room','Title','Cooperation idea','Input jobs','Boot handoffs','Vertical profile'])
    for n,r in rooms.items():w.writerow([n,r.name,r.intent,len(r.steps),r.passes,str(getattr(r,'profile','authored'))])
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',20)
for start in range(11,121,10):
    sheet=Image.new('RGB',(1500,1100),'#e9e4d5');draw=ImageDraw.Draw(sheet)
    for offset,n in enumerate(range(start,start+10)):
        path=OUT/f'rooms/room-{n:03}.png'
        if not path.exists():continue
        im=Image.open(path).convert('RGB');im.thumbnail((294,1040//2))
        x=(offset%5)*300+(300-im.width)//2;y=(offset//5)*550+25
        sheet.paste(im,(x,y));draw.text(((offset%5)*300+8,(offset//5)*550+2),str(n),font=font,fill='#123d31')
    sheet.save(OUT/f'board-{start:03}-{start+9:03}.jpg',quality=90)
print('Wrote 110-room authoring manifest and eleven native review boards.')
