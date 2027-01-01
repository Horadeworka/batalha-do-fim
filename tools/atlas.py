"""Execute na raiz com Python, Pillow e numpy. Arte e paleta de assets/data/core."""
from pathlib import Path
import json, re
import numpy as np
from PIL import Image, ImageOps, ImageDraw

root = Path('assets/data/core/images')
out = Path('art/batalha')
palette = re.search('magenta=(.*)', (root.parent/'team-colors.cfg').read_text(encoding='utf8'))[1].split(',')
# Cada chave corresponde ao ID de uma definição de tropa. O arquivo de saída
# usa o índice estável do recurso, independentemente da ordem desta tabela.
units = {
    'fencer': dict(attack='attack-', ms=[50]*10, repeat=[0], guard='defend-1-', idle='stand-', duration=.50, contact=.52),
    'bowman': dict(attack='bow-attack-', ms=[75,75,100,130,65], repeat=[0], guard='bow-defend', style='bow', duration=.55, contact=.55),
    'spearman': dict(attack='attack-se-', ms=[100,75,100,125], repeat=[1], guard='defend-', idle='stand-s-', style='spear', duration=.49, contact=.52),
    'cavalryman': dict(attack='attack', ms=[80,70,100,100,150,150], guard='defend', idle='breeze', nested=True, duration=.65, contact=.56),
    'mage': dict(attack='attack-magic', ms=[240,250], guard='defend', style='magic', duration=.66, contact=.57, death_time=.85),
    'healer': dict(sprite='white-mage', attack='magic-', ms=[130,170,180], guard='defend', idle='idle-', style='magic', duration=.66, contact=.57),
    'guardian': dict(sprite='shocktrooper', attack='attack-', ms=[85,100,125,50,50,50], guard='defend-', duration=.58, contact=.54),
    'heavyinfantry': dict(attack='attack-', ms=[70]*5+[50]*4+[100,75]+[50]*4, guard='defend-', duration=.93, contact=.58),
    'sergeant': dict(attack='attack-sword-', ms=[75,150,100,75], guard='defend-', duration=.46, contact=.54),
    'horseman': dict(attack='se-attack', ms=[100]*3+[70]*9, guard='se-defend', idle='breeze-', nested=True, duration=.93, contact=.58),
}
catalog = {}
slots = set()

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

for unit_id, spec in units.items():
    name = spec.get('sprite', unit_id)
    style = spec.get('style', 'melee')
    folder = root/'units'/('human-magi' if style == 'magic' else 'human-loyalists')
    if spec.get('nested'):
        folder /= name
    frames = [read(folder/(name+'.png'))]
    index = {}
    def sequence(key, suffix, directory=folder, repeat=()):
        paths = [p for p in directory.glob(name+'-*.png') if re.fullmatch(name+'-'+suffix+r'\d*',p.stem)]
        paths.sort(key=lambda p:int(re.search(r'(\d+)$',p.stem)[1]) if p.stem[-1].isdigit() else 0)
        if paths:
            index[key] = [len(frames),len(paths)+len(repeat)]
            frames.extend(read(p) for p in paths+[paths[i] for i in repeat])
    sequence('attack', spec['attack'], repeat=spec.get('repeat', ()))
    assert index['attack'][1] == len(spec['ms']), name
    index.update(ms=spec['ms'], total_ms=sum(spec['ms']), style=style,
                 duration=spec['duration'], contact=spec['contact'], death_time=spec.get('death_time', .48))
    sequence('guard', spec['guard'])
    if style == 'spear':
        sequence('throw','attack-ranged')
    sequence('death','(?:die-?|death|se-die)')
    sequence('idle','breath-',root/'units/human-idle')
    if 'idle' not in index:
        sequence('idle', spec.get('idle', ''))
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
    definition = Path(f'src/balanceamento/tropas/{unit_id}.tres').read_text(encoding='utf8')
    match = re.search(r'^index = (\d+)$', definition, re.MULTILINE)
    slot = int(match[1]) if match else 0
    assert slot not in slots, f'Índice de atlas duplicado: {slot}'
    slots.add(slot)
    result.save(out/f'{slot}.png')
    print(name,index.get('guard'),index.get('death'),index.get('idle'))
    catalog[unit_id] = index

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
Path('src/Combate/visual/catalogo.gd').write_text('# Gerado por tools/atlas.py\nextends RefCounted\nconst CLASSES = '+json.dumps(catalog,indent=2)+'\nconst ART = '+json.dumps(regions)+'\n',encoding='utf8')
