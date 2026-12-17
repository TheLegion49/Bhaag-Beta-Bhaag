# Run from the project root with Blender 4.2 --background --python models.py
import bpy, math, os
from math import pi
b=bpy.ops
mats={}
def mat(c):
    if c not in mats:
        m=bpy.data.materials.new(c)
        m.diffuse_color=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
        mats[c]=m
    return mats[c]
def shape(c,x,y,z,a,d,h,r=0,kind='ball'):
    if kind=='ball': b.mesh.primitive_uv_sphere_add(segments=12,ring_count=8)
    elif kind=='box': b.mesh.primitive_cube_add()
    else: b.mesh.primitive_cone_add(vertices=16,radius1=1,radius2=kind,depth=2)
    o=bpy.context.object
    o.location=(x,y,z)
    o.scale=(a,d,h)
    o.rotation_euler[1]=r
    o.data.materials.append(mat(c))
    if kind=='box':
        mod=o.modifiers.new('round','BEVEL');mod.width=.24;mod.segments=2
        b.object.modifier_apply(modifier=mod.name)
    else:
        for p in o.data.polygons:p.use_smooth=len(p.vertices)<5
    parts.append(o)
    return o
def part(name,pos):
    b.object.select_all(action='DESELECT')
    for o in parts:o.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    b.object.join()
    o=parts[0];o.name=name
    b.object.transform_apply(location=False,rotation=True,scale=True)
    bpy.context.scene.cursor.location=pos
    b.object.origin_set(type='ORIGIN_CURSOR')
    parts.clear()
S=shape
parts=[]
hair='2a1926';white='fff5dd';eye='210f20';gold='ffb91c';navy='24304c';red='e73326'
for mum in (False,True):
    b.object.select_all(action='SELECT');b.object.delete()
    skin='c76a3a' if mum else 'e99150'
    shirt='b51653' if mum else 'fff3d6'
    bag='ff5224'
    z=1.85 if mum else 1.42
    S(skin,0,0,z,.385,.36,.405,kind='box' if not mum else 'ball')
    S(skin,0,-.19,z-.115,.365,.207,.246)
    S(hair,0,.07,z+.18,.438,.42,.37,kind='ball' if mum else 'box')
    S(hair,0,.215,z,.405,.24,.36)
    S(skin,0,-.409,z-.072,.049,.05,.046)
    for s in [-1,1]:
        S(skin,s*.366,0,z-.054,.089,.07,.109)
        S(hair,s*.361,-.092,z+.09,.058,.154,.163)
        S(white,s*.153,-.361,z-.019,.088,.041,.113)
        S(eye,s*.143,-.393,z-.02,.056,.029,.086)
        S(white,s*.143-.014,-.421,z+.012,.018,.01,.023)
        S(hair,s*.15,-.378,z+.122,.102,.024,.026,-s*.35 if mum else s*.23)
        if mum:
            S(gold,s*.415,-.04,z-.154,.046,.038,.068)
            S(hair,s*.19,-.233,z+.296,.261,.171,.14,s*.47)
        else:
            S(hair,s*.21,-.291,z+.299,.23,.154,.126,-.29)
    if mum:
        S(hair,0,.392,z+.422,.27,.268,.251)
        S(gold,0,.33,z+.389,.275,.23,.14)
        S(red,0,-.361,z+.148,.037,.032,.043)
        S('8e1933',0,-.384,z-.193,.096,.019,.024)
    else:
        S(eye,0,-.386,z-.2,.097,.025,.064)
        S('ff6460',0,-.405,z-.226,.055,.014,.022)
        S(hair,.024,-.38,z+.268,.172,.115,.098,-.7)
        S(hair,-.142,.022,z+.518,.092,.1,.171,-.88)
    part('Head',(0,0,z))
    hip=.91 if mum else .59
    S(shirt,0,0,hip+.22,.279,.184,.34,kind='box')
    if mum:
        S('f42850',0,0,.675,.40,.335,.556,kind=.62)
        S(gold,0,0,.185,.404,.338,.047,kind=.96)
        for s in (-1,1):
            S('ff6925',0,s*.195,1.231,.136,.058,.42,.723,kind='box')
            S(gold,-.083,s*.247,1.26,.02,.02,.42,.723)
        S('f42850',.19,.235,.978,.147,.035,.561,-.064,kind='box')
        S(gold,.159,.27,.468,.146,.022,.037,kind='box')
    else:
        S(navy,0,0,.535,.27,.183,.14,kind='box')
        S(red,0,-.2,.867,.053,.03,.166,kind='box')
        for s in (-1,1):
            S(navy,s*.186,-.171,.861,.033,.035,.218,s*.065,kind='box')
        S('124577',0,.199,.804,.285,.166,.351,kind='box')
        S('00aacc',0,.26,.85,.271,.123,.289,kind='box')
        S(bag,0,.372,.707,.24,.068,.139,kind='box')
        S(gold,0,.44,.753,.204,.012,.015,kind='box')
        S(white,0,.386,.988,.09,.014,.071,kind='box')
        S('005890',0,.397,.988,.047,.009,.035,kind='box')
    part('Body',(0,0,hip))
    for s,t in [(-1,'L'),(1,'R')]:
        x=s*.337; sh=hip+.384
        S(shirt,x,0,sh-.065,.115,.125,.166)
        S(skin,x,0,sh-.225,.083,.091,.167)
        S(skin,x,-.108,sh-.335,.077,.16,.084)
        S(skin,x,-.236,sh-.324,.095,.093,.099)
        if mum:
            S(gold,x,-.165,sh-.337,.099,.043,.102)
            if s==-1:
                S('823912',x,-.262,sh-.035,.039,.039,.494,kind=1)
                S('d28632',x,-.262,sh-.005,.088,.088,.268,kind=1)
        part('Arm'+t,(x,0,sh))
        x=s*.144
        S(navy if not mum else 'd91e51',x,0,hip-.12,.125,.14,.19,kind='box')
        S(skin,x,0,hip-.294,.085,.094,.121)
        if not mum:S(white,x,0,.18,.095,.109,.115,kind='box')
        S(navy,x,-.051,.09,.119,.188,.087,kind='box')
        S(white if not mum else gold,x,-.054,.032,.121,.19,.029,kind='box')
        part('Leg'+t,(x,0,hip))
    b.export_scene.gltf(filepath=os.path.abspath(('mummy' if mum else 'chintu')+'.glb'),export_yup=True,export_format='GLB',export_cameras=False,export_lights=False)

