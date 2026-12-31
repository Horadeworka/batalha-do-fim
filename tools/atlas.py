"""Execute na raiz com Python, Pillow e numpy. Arte e paleta de assets/data/core."""
from pathlib import Path
import json, re
import numpy as np
from PIL import Image, ImageOps, ImageDraw

root = Path('assets/data/core/images')
out = Path('art/batalha')
palette = re.search('magenta=(.*)', (root.parent/'team-colors.cfg').read_text(encoding='utf8'))[1].split(',')
names = 'fencer bowman spearman cavalryman mage white-mage shocktrooper heavyinfantry sergeant horseman'.split()
attacks = 'attack- bow-attack- attack-se- attack attack-magic magic- attack- attack- attack-sword- se-attack'.split()
# Cadências de units/humans, com recuperação explícita no último quadro.
times = [[50]*10,[75,75,100,130,65],[100,75,100,125],[80,70,100,100,150,150],
         [240,250],[130,170,180],[85,100,125,50,50,50],[70]*5+[50]*4+[100,75]+[50]*4,
         [75,150,100,75],[100]*3+[70]*9]
catalog = []

def read(path):
    return Image.open(path).convert('RGBA')

def recolor(im, color):
    table = {}
    for i, value in enumerate(palette):
        t = (10 if not i else i)/10
        table[tuple(bytes.fromhex(value.strip()))] = tuple(round(c*min(1,t)+(255-c)*max(0,t-1)) for c in color)
    a = np.array(im)
    rgb = a[:,:,:3].astype('int32')
    keys = rgb @ [65536,256,1]
    for key, val in table.items():
        a[keys == int.from_bytes(bytes(key),'big'),:3] = val
    return Image.fromarray(a)

for k,name in enumerate(names):
    folder = root/'units'/('human-magi' if k in (4,5) else 'human-loyalists')
    if k in (3,9):
        folder /= name
    frames = [read(folder/(name+'.png'))]
    index = {}
    def sequence(key, suffix, directory=folder, repeat=()):
        paths = [p for p in directory.glob(name+'-*.png') if re.fullmatch(name+'-'+suffix+r'\d*',p.stem)]
        paths.sort(key=lambda p:int(re.search(r'(\d+)$',p.stem)[1]) if p.stem[-1].isdigit() else 0)
        if paths:
            index[key] = [len(frames),len(paths)+len(repeat)]
            frames.extend(read(p) for p in paths+[paths[i] for i in repeat])
    sequence('attack',attacks[k],repeat={0:[0],1:[0],2:[1]}.get(k,()))
    assert index['attack'][1]==len(times[k]), name
    index['ms']=times[k]
    sequence('guard',['defend-1-','bow-defend','defend-','defend','defend','defend','defend-','defend-','defend-','se-defend'][k])
    if k==2:
        sequence('throw','attack-ranged')
    sequence('death','(?:die-?|death|se-die)')
    sequence('idle','breath-',root/'units/human-idle')
    if 'idle' not in index:
        sequence('idle',['stand-','','stand-s-','breeze','','idle-','','','','breeze-'][k])
    for key,pattern in [('up','(?:ne-bow-attack-|attack-ne-|ne-attack)'),('north','(?:attack-n-|n-attack)'),('south','(?:attack-s-|s-attack)')]:
        sequence(key,pattern)
    sheet=read(root/'units/w2-walk/loyalists'/(name+'.png'))
    index['walk']=len(frames)
    frames.extend(sheet.crop((x,y,x+72,y+72)) for y in range(0,288,72) for x in range(0,1152,72))
    atlas=Image.new('RGBA',(96*16,96*((len(frames)+15)//16)))
    for i,im in enumerate(frames):
        atlas.alpha_composite(im,(i%16*96+48-im.width//2,i//16*96+48-im.height//2))
    result=Image.new('RGBA',(atlas.width,atlas.height*2))
    for side,color in enumerate([(28,167,245),(237,57,31)]):
        result.paste(recolor(atlas,color),(0,atlas.height*side))
    result.save(out/f'{k}.png')
    print(name,index.get('guard'),index.get('death'),index.get('idle'))
    catalog.append(index)

# Placas com bordas irregulares sobre um tapete contínuo.
pieces={}
def add(key,path,ground=False):
    im=read(root/(path+'.png'))
    if ground:
        im=ImageOps.fit(im,(72,72))
        y,x=np.mgrid[-36:36,-36:36]
        edge=np.maximum(abs(y),abs(x)*.866+abs(y)*.5)
        mask=np.clip((31-edge+np.random.default_rng(len(pieces)).normal(0,1.8,edge.shape))*13,0,255)
        im.putalpha(Image.fromarray(np.minimum(mask,np.array(im.getchannel('A'))).astype('uint8')))
    else:
        im=im.crop(im.getbbox())
    im.thumbnail((144,144),Image.Resampling.LANCZOS)
    pieces[key]=im

for key,path in dict(green='grass/green',dry='grass/dry',hill='hills/regular',soil='flat/dirt',pine='forest/pine-small',flowers='embellishments/flowers-mixed',stones='embellishments/stones-small').items():
    for i in range(4):
        p='terrain/'+path+(str(i+1) if i else '')
        add(key+str(i),p if (root/(p+'.png')).exists() else 'terrain/'+path,key in ['green','dry','hill','soil'])
for path in """terrain/embellishments/plants/desert-plant-small terrain/embellishments/fence-ne terrain/embellishments/farm-veg-spring
terrain/misc/rails-n-s terrain/castle/keep-convex-tl terrain/castle/keep-convex-tr terrain/castle/castle-convex-l terrain/castle/castle-convex-r terrain/castle/keep-tile terrain/castle/castle-tile terrain/village/human terrain/village/human-city
scenery/mine-abandoned scenery/rock1 scenery/rock2 scenery/rock3 scenery/rock4 scenery/castle-ruins scenery/temple-cracked1
scenery/circle-magic-glow scenery/tent-fancy-red scenery/tent-shop-weapons scenery/dwarven-doors-closed
items/hammer items/anvil items/gold-coins-large items/straw-bale1 items/dummy items/ball-blue items/armor items/box
scenery/slab1 projectiles/spear-n projectiles/missile-n projectiles/fireball-n projectiles/whitemissile-n halo/illuminates-aura""".split():
    add(path.split('/')[-1],path)
for prefix,count in [('flags/flag-',4),('projectiles/fireball-impact-',16),('projectiles/whitemissile-impact-',8),('halo/holy/halo',6)]:
    for i in range(1,count+1):
        add(prefix.split('/')[-1]+str(i),prefix+str(i))
for key in ['ring','shadow','grid']:
    im=Image.new('RGBA',(192,96) if key!='grid' else (200,176))
    pen=ImageDraw.Draw(im)
    if key=='ring':
        pen.ellipse((3,3,188,92),outline='white',width=7)
    elif key=='shadow':
        for j in range(42):
            pen.ellipse((2*j,j,191-2*j,95-j),fill=(16,12,6,min(156,j*7)))
    else:
        pen.line([(1,88),(50,2),(150,2),(199,88)],fill='white',width=4)
    pieces[key]=im.resize((im.width//4,im.height//4),Image.Resampling.LANCZOS)
atlas=Image.new('RGBA',(1440,144*((len(pieces)+9)//10)))
regions={}
for i,(key,im) in enumerate(pieces.items()):
    pos=(144*(i%10),144*(i//10))
    atlas.paste(im,pos)
    regions[key]=[*pos,*im.size]
atlas.save(out/'campo.png')
Path('src/batalha/catalogo.gd').write_text('# Gerado por tools/atlas.py\nextends RefCounted\nconst CLASSES = '+json.dumps(catalog)+'\nconst ART = '+json.dumps(regions)+'\n',encoding='utf8')

