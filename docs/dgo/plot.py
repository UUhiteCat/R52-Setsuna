"""Reproduce the 28 ISO charts with Python 3 and Pillow. Only pdr.csv is read."""
from pathlib import Path
from functools import lru_cache
import csv
import math
import os
from PIL import Image, ImageDraw, ImageFont, ImageColor

base = Path(__file__).resolve().parent
with (base/'pdr.csv').open(encoding='utf-8-sig') as f:
    data = [{key:float(v) for key,v in row.items()} for row in csv.DictReader(f)]
assert [r['iso'] for r in data] == [100,125,160,200,250,320,400,500,640,800,1000,1250,1600,2000,
                                   2500,3200,4000,5000,6400,8000,10000,12800,16000,20000,25600,32000,40000,51200]
for row in data:
    diff = row['gain_file']
    assert abs(row['adc_on']-row['adc_off']-row['gain']) < 1e-6
    assert abs(row['file_on']-row['file_off']-diff) < 1e-6
    assert abs(row['headroom_est']-row['shadow_cost_est']-diff) < 1e-6
    for which in ['off','on']:
        assert abs(row['above_'+which]-row['lower_'+which]-row['file_'+which]) < 1e-6
    assert abs(row['above_off']-3) < 1e-6
    assert abs(row['above_on']-3-row['headroom_est']) < 1e-6

S = 2
bg,ink,soft,rule='#111820','#F4F8FD','#B3C3D4','#304152'
gold,cyan='#FFC56B','#8BD8EF'
@lru_cache(None)
def font(n,bold):
    return ImageFont.truetype(os.environ.get('DGO_FONT_BOLD' if bold else 'DGO_FONT',
        str(Path(os.environ.get('WINDIR', '.')) / 'Fonts' / ('msyhbd.ttc' if bold else 'msyh.ttc'))),round(n*S))

def xy(x,y):
    return round(x*S),round(y*S)
def text(x,y,t,n=20,c=ink,anchor='lm',b=False):
    d.text(xy(x,y),t,fill=c,font=font(n,b),anchor=anchor)
def line(x,y,u,v,c=rule,w=1):
    d.line([xy(x,y),xy(u,v)],fill=c,width=round(S*w))
def box(x,y,u,v,c):
    d.rectangle([xy(x,y),xy(u,v)],fill=c)
def dot(x,y,r,fill,outline,w=2):
    d.ellipse([xy(x-r,y-r),xy(x+r,y+r)],fill,outline,round(S*w))
def fade(a,b,t):
    return tuple(round(v+(u-v)*t) for v,u in zip(ImageColor.getrgb(a),ImageColor.getrgb(b)))
def sign(x):
    return f'{x:+.2f}'.replace('-','−')

def distribution(first, name):
    global d
    block=data[first:first+14]
    img=Image.new('RGB',xy(1770,1040),bg)
    d=ImageDraw.Draw(img)
    text(46,40,'EOS R5 MARK II     /     DGO RAW                                      '+('01   /   02' if first==0 else '02   /   02'),20,cyan,b=True)
    text(44,96,'动态范围分配    ISO %d–%d'%(block[0]['iso'],block[-1]['iso']),39,b=True)
    for x,c,t in [(1194,'#BDC5CF','左柱   关闭'),(1388,gold,'右柱   开启')]:
        box(x,28,x+25,40,c)
        box(x,42,x+25,54,'#647284' if x==1194 else cyan)
        text(x+38,41,t,21,ink,b=True)
    text(1724,95,'同档同曝光   /   文件白位口径   /   单位 EV',22,soft,'rm')
    line(44,140,1726,140)
    step=112
    def x(i):return 211+i*step
    def y(ev):return 436-ev*39
    text(42,199,'高光',23,gold,b=True)
    text(42,477,'暗部',23,cyan,b=True)
    for z in range(-9,7):
        if z==0:continue
        line(154,y(z),1724,y(z),rule if z%2==0 else '#223140')
        text(136,y(z),('%+d'%z).replace('-','−'),17,soft,'rm')
    for i in range(13):
        line(x(i)+56,163,x(i)+56,810,'#223140')
    for i,row in enumerate(block):
        mid=x(i)
        if row['iso'] in (500,1600,4000):box(mid-54,820,mid+54,947,'#1d2e3e')
        for on in (False,True):
            k='on' if on else 'off'
            c=mid+(26 if on else -26)
            top=row['above_'+k]
            bottom=row['lower_'+k]
            for z in range(math.floor(bottom),math.ceil(top)):
                a=max(z,bottom);b=min(z+1,top)
                col=fade('#243242','#F2F4F8',((a+b)/2-bottom)/(top-bottom))
                if on:
                    col=fade('#B8702A','#FFECD0',min(1,(z+1)/top)) if z>=0 else fade('#16435C','#A0E0F1',((a+b)/2-bottom)/(-bottom))
                box(c-20,y(b),c+20,y(a),col)
                if b-a>.09:line(c-20,y(a),c+20,y(a),bg,1.6)
            line(c-20,y(top),c+20,y(top),gold if on else '#dae0e9',2)
            line(c-20,y(bottom),c+20,y(bottom),cyan if on else '#b6c5d4',2)
            col=gold if on else '#D5DFE9'
            text(c,y(top)-17,sign(top),16.5,col,'mm',True)
            text(c,y(bottom)+18,sign(bottom),16.5,cyan if on else '#CAD4E2','mm',True)
            text(c,883,f"{row['file_'+k]:.2f}",17,cyan if on else soft,'mm',True)
        text(mid,840,str(int(row['iso'])),21,ink,'mm',True)
        text(mid,922,sign(row['gain_file']),21,cyan if row['gain_file']>0 else gold,'mm',True)
    line(137,y(0),1725,y(0),gold,2.3)
    text(42,y(0),'中灰   0',21,gold,b=True)
    line(44,817,1726,817)
    text(42,840,'设定 ISO',19,ink,b=True)
    text(42,883,'总范围',18,soft)
    text(42,922,'净增益',20,cyan,b=True)
    line(44,954,1726,954)
    text(42,993,'中灰参考',20,gold,b=True)
    text(158,993,'以普通 RAW 文件白位下方 3 EV 为示例中灰。上下端随参考点移动，两端的相对变化和总范围不变。',20,soft)
    text(1723,993,'每格 1 EV',20,soft,'rm')
    img.save(base/name)

def curve():
    global d
    navy='#15334E';muted='#526D84';grid='#DCE6ED'
    teal='#007B70';blue='#3466A9';orange='#B95920'
    img=Image.new('RGB',xy(1580,1060),'white')
    d=ImageDraw.Draw(img)
    text(51,43,'EOS R5 MARK II    /    V7.3.1-CFG2    /    56 张 CR3',21,teal,b=True)
    text(48,103,'DGO 开关前后的动态范围',43,navy,b=True)
    text(50,155,'电子前帘   ·   低速连拍 L   ·   45 mm   ·   F4.5   ·   1/1000 秒',22,muted)
    for x,c,t in [(1075,blue,'关闭 DGO'),(1320,teal,'开启 DGO')]:
        line(x,99,x+63,99,c,4)
        dot(x+31,99,7,c,'white',2)
        text(x+77,99,t,24,c,b=True)
    text(1520,155,'按 PTP 公开定义估算   ·   14 位满量程',21,muted,'rm')
    def px(i):return 110+51.6*i
    def py(v):return 212+(12-v)*52
    def pz(v):return 938-v*52
    for i in range(0,28,3):
        line(px(i),206,px(i),py(3),'#EAF1F6')
        line(px(i),770,px(i),938,'#eaf1f6')
        text(px(i),979,str(int(data[i]['iso'])),21,muted,'mm',True)
    for n in range(3,13):
        line(94,py(n),1524,py(n),grid)
        text(73,py(n),str(n),21,muted,'rm')
    text(72,188,'EV',18,muted,'rm',True)
    for mode,c in [('adc_off',blue),('adc_on',teal)]:
        dots=[(px(i),py(row[mode])) for i,row in enumerate(data)]
        d.line([xy(x,y) for x,y in dots],fill=c,width=5*S,joint='curve')
        for i,(x,y) in enumerate(dots):dot(x,y,6,c,'white',1.8)
        text(x,y-34,f"{data[-1][mode]:.2f}",22,c,'rm',True)
    x,y=px(7),py(data[7]['adc_off'])
    dot(x,y,14,None,orange,3)
    line(x,y+15,x,401,orange,2)
    text(x,430,'ISO 500',23,orange,'mm',True)
    text(x,462,'普通 RAW 回升',21,muted,'mm')
    x,y=px(12),py(data[12]['adc_on'])
    dot(x,y,14,None,orange,3)
    line(x+6,y-13,x+33,245,orange,2)
    text(x+46,243,'ISO 1600',23,orange,b=True)
    text(x+46,277,'DGO 低路首次请求 ISO 500',21,muted)
    text(px(16)+58,py(data[16]['adc_on'])-19,'ISO 4000',21,teal,b=True)
    text(50,732,'净增益',27,navy,b=True)
    text(174,733,'开启 − 关闭，单位 EV',20,muted)
    text(1521,732,'ISO 4000–51200   ·   中位数 +2.95 档',24,teal,'rm',True)
    for n in range(4):
        line(94,pz(n),1524,pz(n),grid if n else '#7A91A2')
        text(73,pz(n),str(n),20,muted,'rm')
    for i,row in enumerate(data):
        a=row['gain']; x=px(i)
        highlight=i in (0,3,6,9,12,16,21,27)
        c=teal if a>0 else '#C5512A'
        box(x-16,min(pz(a),938),x+16,max(pz(a),938),c if highlight else '#54A89F')
        if highlight:text(x,min(pz(a),938)-20,sign(a),20,c,'mm',True)
    text(48,1026,'两条曲线均来自本次同机拍摄，每档每种模式各一张。',20,muted)
    text(1524,1026,'设定 ISO   ·   每点间隔 1/3 档',20,muted,'rm')
    img.save(base/'pdr.png')

if __name__=='__main__':
    curve()
    distribution(0,'latitude-100-2000.png')
    distribution(14,'latitude-2500-51200.png')
