#pragma once
#include <cstdint>
using Color=uint32_t;
struct Vertex {
    float x,y,z,nx,ny,nz;
    Color color;
    uint32_t flags;
};
enum Finish { Steel=1, Zinc, Rock, Snow, Rubber, Window, Beacon, Frost, Tower, Wall, Ceramic, Reflector, Paint, Headlight, Sign, GroundShade, Brass, Casing, Shed, Deck };
struct Part { size_t begin,count; float t0,t1; };
struct SiteLight { V4 position,axis,settings; };
struct Builder {
    vector<Vertex> verts;
    vector<Part> parts;
    vector<SiteLight> lamps;
    mt19937 rng{64183};
    float rnd(){return (rng()>>8)*(1.f/16777216.f);}
    float rand(float a,float b){return lerp(a,b,rnd());}
    Color pick(initializer_list<Color> colors){return colors.begin()[rng()%colors.size()];}
    int group=0;
    V3 O={0,0,0},X={1,0,0},Y={0,1,0},Z={0,0,1};
    void basis(V3 o={0,0,0},float az=0,int index=0,float scale=1){
        O=o;X=V3{cosf(az),sinf(az),0}*scale; Y=V3{-sinf(az),cosf(az),0}*scale; Z=V3{0,0,scale};group=index;
    }
    void begin(float start,float end){basis();parts.push_back({verts.size(),0,start,end});}
    void finish(){parts.back().count=verts.size()-parts.back().begin;}
    V3 world(V3 p){return O+X*p.x+Y*p.y+Z*p.z;}
    void light(V3 at,V3 direction,float span,float power,int type=0){
        V3 a=world(at),d=world(at+direction*span)-a;
        lamps.push_back({{a.x,a.y,a.z,float(group)},{d.x,d.y,d.z,power},{parts.back().t0,parts.back().t1,float(type),rnd()}});
    }
    V3 normal(V3 n){return simd_normalize(X*n.x+Y*n.y+Z*n.z);}
    void emit(V3 p,V3 n,Color c,Finish mat){
        p=world(p);n=normal(n);
        verts.push_back({p.x,p.y,p.z,n.x,n.y,n.z,c,uint32_t(mat+group*256)});
    }
    void tri(V3 a,V3 b,V3 c,Color color,Finish mat){
        V3 n=simd_normalize(simd_cross(b-a,c-a));
        emit(a,n,color,mat);emit(b,n,color,mat);emit(c,n,color,mat);
    }
    void face(V3 a,V3 b,V3 c,V3 d,Color color,Finish mat){
        tri(a,b,c,color,mat);tri(c,d,a,color,mat);
    }
    void cuboid(V3 p,V3 x,V3 y,V3 z,Color color,Finish mat){
        for(int side:{-1,1}){
            V3 a=p+z*float(side),b=p+x*float(side),c=p+y*float(side);
            V3 X=x*float(side),Y=y*float(side),Z=z*float(side);
            face(a-X-y,a+X-y,a+X+y,a-X+y,color,mat);
            face(b-Y-z,b+Y-z,b+Y+z,b-Y+z,color,mat);
            face(c-Z-x,c+Z-x,c+Z+x,c-Z+x,color,mat);
        }
    }
    void box(V3 p,V3 dims,Color c,Finish mat=Steel){
        cuboid(p,{dims.x*.5f,0,0},{0,dims.y*.5f,0},{0,0,dims.z*.5f},c,mat);
    }
    void beam(V3 a,V3 b,float w,Color color,Finish mat=Steel,float h=0.f){
        V3 z=(b-a)*.5f, n=simd_normalize(z);
        V3 x=simd_normalize(simd_cross(n,abs(n.z)>.99f?V3{1,0,0}:V3{0,0,1}));
        V3 y=simd_cross(n,x);
        cuboid((a+b)*.5f,x*(.5f*w),y*(.5f*(h>0?h:w)),z,color,mat);
    }
    void pipe(V3 a,V3 b,float r,Color color,Finish mat=Steel,int sides=8,bool caps=true){
        V3 z=simd_normalize(b-a);
        V3 x=simd_normalize(simd_cross(z,abs(z.z)>.99f?V3{1,0,0}:V3{0,0,1}));
        V3 y=simd_cross(z,x);
        V3 u=x;
        for(int i=1;i<=sides;i++){
            float phi=2*PI_F*i/sides;
            V3 v=x*cosf(phi)+y*sinf(phi);
            face(a+u*r,a+v*r,b+v*r,b+u*r,color,mat);
            if(caps){tri(b,b+u*r,b+v*r,color,mat);tri(a,a+v*r,a+u*r,color,mat);}
            u=v;
        }
    }
};
#include "liner.hpp"
#include "mining.hpp"
#include "traffic.hpp"
#include "station.hpp"
#include "opening.hpp"
void build(Builder& mesh){
    buildLiner(mesh);
    pitTransit(mesh);
    yard::machines(mesh);
    haulRoads(mesh);
    beaconStation(mesh,V3{3.94f,-1771.88f,82.70f},6.61f,15.f,24.46f);
    cargoDrones(mesh);
    baseCamp(mesh);
    rimHeadworks(mesh);
}
