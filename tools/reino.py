"""Compõe o tabuleiro e as miniaturas com o acervo de Battle for Wesnoth."""
from pathlib import Path
from functools import lru_cache
import random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

root=Path("assets/data/core/images")
dest=Path("art/reino")
dest.mkdir(exist_ok=True)
rng=random.Random(71)
randoms=np.random.default_rng(12)

@lru_cache(None)
def sprite(name):
    im=Image.open(root/(name+".png")).convert("RGBA")
    return im.crop(im.getbbox())

def put(canvas,name,x,y,w):
    im=sprite(name) if isinstance(name,str) else name
    h=round(w*im.height/im.width)
    canvas.alpha_composite(im.resize((w,h),Image.Resampling.NEAREST),(round(x-w/2),round(y-h/2)))

def tone(im,side):
    data=np.array(im)
    r,g,b=data[:,:,:3].astype(float).transpose(2,0,1)
    mask=(r>g*1.26)&(r>b*1.3)
    strength=r[mask]/170
    data[mask,:3]=np.clip(strength[:,None]*([44,149,236] if side==0 else [227,57,42]),0,255)
    return Image.fromarray(data)

castle="terrain/castle/"
tower=sprite(castle+"keep-convex-bl").crop((12,0,48,65))
gate=sprite(castle+"keep-tile").crop((8,0,64,58))
for team in range(2):
    im=Image.new("RGBA",(180,108))
    for x in [56,91,125]: put(im,"terrain/flat/road",x,76,64)
    for x in [51,128]: put(im,castle+"castle-tile",x,60,64)
    for x in [75,106]: put(im,gate,x,46,63)
    put(im,gate,90,50,62)
    put(im,tower,88,34,36)
    for x in [31,145]: put(im,tower,x,62,33)
    put(im,gate,90,71,69)
    for x in [52,123]: put(im,tower,x,71,33)
    tone(im,team).save(dest/f"castelo{team}.png")
    wall=Image.new("RGBA",(90,810))
    for y in range(0,850,44):
        put(wall,"terrain/bridge/stonebridge-s",44,y,54)
    for y in range(10,840,86):
        put(wall,castle+"castle-convex-bl",36,y,40)
        put(wall,castle+"castle-convex-br",51,y+7,39)
    for y in [242,545]:
        put(wall,castle+"castle-tile",45,y,69)
        put(wall,tower,42,y-27,42)
    put(wall,gate,45,408,88)
    tone(wall,team).save(dest/f"muralha{team}.png")

W,H=1090,900
Y,X=np.mgrid[:H,:W]
def noise(size):
    return np.array(Image.fromarray(randoms.standard_normal((H//size,W//size)).astype("float32")).resize((W,H),Image.Resampling.BICUBIC))
def mask(field):
    return Image.fromarray(np.clip(field*255,0,255).astype("uint8"))
def carpet(name):
    source=np.array(sprite("terrain/"+name))
    h,w=source.shape[:2]
    if w<100: source=source[15:57,15:57]
    h,w=source.shape[:2]
    return Image.fromarray(source[Y%h,X%w,:3])

fine=noise(2)
cloud=noise(55)
mid=noise(14)
grass=carpet("grass/green")
ground=Image.composite(carpet("grass/dry"),grass,mask(0.24+0.23*cloud+0.09*mid))
ground=Image.composite(carpet("flat/dirt"),ground,mask(0.13+0.09*mid))
river=402+31*np.sin((X-235)/126)+10*np.sin(X/52)+3*noise(31)
edge=abs(Y-river)-23-3*mid-1.5*fine
roads=Image.new("L",(W,H))
pen=ImageDraw.Draw(roads)
for points in [
 [(550,150),(417,185),(363,236),(283,305),(221,345),(204,409),(144,480),(246,540),(382,552),(449,659),(550,728)],
 [(550,150),(694,193),(746,256),(807,305),(864,355),(879,417),(939,480),(838,526),(711,552),(627,653),(550,728)],
 [(550,150),(527,265),(551,365),(550,472),(518,549),(550,728)],
 [(283,305),(400,278),(527,265),(676,281),(807,305)],
 [(382,552),(518,549),(711,552)]]:
    pen.line(points,255,16,joint="curve")
soft=np.array(roads.filter(ImageFilter.GaussianBlur(5)))/255
ground=Image.composite(carpet("flat/dirt"),ground,mask(soft*1.6+fine*0.05))
ground=Image.composite(carpet("flat/road"),ground,mask(soft*1.8-0.68+fine*0.12))
ground=Image.composite(carpet("flat/dirt"),ground,mask((12-edge)/10))
water=np.array(carpet("water/water01"),float)*[0.75,1.42,1.72]
water+=np.clip(edge+13,0,13)[:,:,None]*6
ground=Image.composite(Image.fromarray(np.clip(water,0,255).astype("uint8")),ground,mask((2-edge)/4))
light=np.clip(1.02+0.05*cloud+0.035*mid,0.75,1.16)
scene=Image.fromarray(np.clip(np.array(ground)*light[:,:,None]*[0.93,1.01,0.98],0,255).astype("uint8")).convert("RGBA")
points=[(550,728),(550,141),(283,305),(807,305),(144,480),(939,480),(382,552),(711,552)]
objects=[]
for i in range(1700):
    x=rng.randrange(W)
    y=rng.randrange(45,875)
    if min(((x-a)/103)**2+((y-b)/76)**2 for a,b in points)<1 or soft[y,x]>.1: continue
    if edge[y,x]<6: continue
    outer=min(x,W-x,y-40,870-y)
    if outer<85 and rng.random()<0.26:
        path="mountains/"+rng.choice(["basic","basic2","basic3"])
        w=rng.randrange(79,129)
    elif outer<60 or cloud[y,x]+mid[y,x]*0.38>0.72:
        path="forest/"+rng.choice(["mixed-summer","pine","pine2","deciduous-summer"])
        w=rng.randrange(43,85)
    else:
        if rng.random()<0.64: continue
        path="embellishments/"+rng.choice(["stones-small","flowers-mixed","rocks","flowers-mixed2"])
        w=rng.randrange(16,38)
    objects.append((y,x,path,w))
for y,x,path,w in sorted(objects):
    put(scene,"terrain/"+path,x,y-0.33*w,w)
for x in [205,550,875]:
    y=river[400,x]
    put(scene,"terrain/bridge/stonebridge-n",x,y-22,59)
    put(scene,"terrain/bridge/stonebridge-s",x,y+21,59)
for a,b in points:
    for i in range(3):
        put(scene,"terrain/flat/road",a+25*(i-1),b+7,49)
fade=np.clip(np.minimum.reduce([X,W-X,Y-60,834-Y])/75,0,1)
pixels=np.array(scene.convert("RGB"))*(0.68+fade[:,:,None]*0.32)
Image.fromarray(pixels.astype("uint8")).save(dest/"vale.png")

layouts=[
 [("terrain/mountains/basic",72,49,90),("scenery/rock1",40,70,33),("terrain/misc/rails-n-s",78,83,21),("scenery/mine-abandoned",77,57,64),("items/gold-coins-large",112,77,28)],
 [("terrain/mountains/basic3",85,52,94),("scenery/rock1",47,57,40),("scenery/rock3",103,68,39),("scenery/slab1",61,78,35),("items/hammer",80,72,26)],
 [(gate,75,51,76),(tower,37,57,32),(tower,109,57,32),("items/armor",84,81,18)],
 [("scenery/circle-magic-glow",75,65,91),("scenery/temple1",76,49,72),("items/ball-blue",48,71,19),("items/ball-blue",103,71,19)],
 [("terrain/embellishments/farm-veg-spring",83,68,75),("terrain/village/human-city",57,53,71),("scenery/windmill-01",101,44,60),("items/straw-bale1",76,79,19)],
 [("scenery/tent-fancy-red",56,49,74),("scenery/tent-shop-weapons",97,68,61),("items/dummy",37,74,20),("items/box",64,81,19)]]
for i,layout in enumerate(layouts):
    im=Image.new("RGBA",(150,100))
    for args in layout: put(im,*args)
    im.save(dest/f"local{i+2}.png")
