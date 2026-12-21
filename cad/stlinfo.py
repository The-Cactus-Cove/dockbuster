#!/usr/bin/env python3
"""Print bounding box, volume and connected parts' bounding boxes of an STL."""
import sys, struct
def load(p):
    d=open(p,'rb').read()
    tris=[]
    if d[:5]==b'solid' and b'facet' in d[:300]:
        v=[]
        for l in d.decode(errors='ignore').splitlines():
            l=l.strip()
            if l.startswith('vertex'):
                v.append(tuple(map(float,l.split()[1:4])))
                if len(v)==3: tris.append(v); v=[]
    else:
        n=struct.unpack('<I',d[80:84])[0]
        for i in range(n):
            o=84+i*50; f=struct.unpack('<12f',d[o:o+48])
            tris.append([f[3:6],f[6:9],f[9:12]])
    return tris
def vol(tris):
    s=0
    for a,b,c in tris:
        s+=a[0]*(b[1]*c[2]-b[2]*c[1])-a[1]*(b[0]*c[2]-b[2]*c[0])+a[2]*(b[0]*c[1]-b[1]*c[0])
    return s/6
def bbox(tris):
    pts=[p for t in tris for p in t]
    return [round(min(p[i] for p in pts),2) for i in range(3)],[round(max(p[i] for p in pts),2) for i in range(3)]
tris=load(sys.argv[1])
print('tris',len(tris),'volume',round(vol(tris),2),'bbox',bbox(tris))
# connected components by shared vertices
par={}
def f(x):
    while par.setdefault(x,x)!=x: par[x]=par[par[x]]; x=par[x]
    return x
for t in tris:
    k=[tuple(round(c,4) for c in p) for p in t]
    for p in k[1:]: par[f(p)]=f(k[0])
groups={}
for t in tris:
    groups.setdefault(f(tuple(round(c,4) for c in t[0])),[]).append(t)
if len(sys.argv)>2:
  for g in sorted(groups.values(),key=lambda g:-abs(vol(g))):
    print('  part vol',round(vol(g),2),'bbox',bbox(g))
