#include <metal_stdlib>
using namespace metal;
struct Frame {
    float4 screen,jitter,eye,right,up,look,globe,axis,orbit,sun,grade,weather,land,well;
    float4 model[44];
    float4 shoreOrigin,shoreU,shoreV,shoreW,limbShift;
};
using Volume=texture3d<float,access::sample>;
using Target=texture2d<float,access::write>;
using Image=texture2d<float,access::sample>;
constant float PI=3.141592654f;
constexpr sampler trilinear(coord::normalized,address::repeat,filter::linear);
constexpr sampler linearClamp(coord::normalized,address::clamp_to_edge,filter::linear);
inline float2 pixel(uint2 id,constant Frame& f){return (float2(id)+.5f+f.jitter.xy)*f.jitter.zw;}
inline float sq(float x){return x*x;}
inline float g(float x){return exp(-x*x);}
inline float ss(float a,float b,float x){float u=saturate((x-a)/(b-a));return u*u*(3.f-2.f*u);}
inline float2 rot(float2 p,float a){return float2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y);}
inline float seam(float x){return abs(fract(x+.5f)-.5f);}
inline float hash(float2 p){
    float3 p3=fract(p.xyx*float3(.1031f,.1030f,.0973f));
    p3+=dot(p3,p3.yzx+33.33f);
    return fract((p3.x+p3.y)*p3.z);
}
inline float hash1(float p) {return hash(float2(p,p*.723f));}
inline float vn(float2 p){
    float2 i=floor(p),q=fract(p);q=q*q*(3.f-2.f*q);
    return mix(mix(hash(i),hash(i+float2(1,0)),q.x),mix(hash(i+float2(0,1)),hash(i+1),q.x),q.y);
}
inline float4 random4(Volume vol,float3 p){return vol.sample(trilinear,(p+.5f)/128.f);}
inline float vnoise(Volume vol,float3 p){return random4(vol,p).x;}
inline float snoise(Volume vol,float3 p){return vnoise(vol,p)*2.f-1.f;}
inline float3 turn(float3 p){return float3(dot(p,float3(.36,.48,-.8)),dot(p,float3(-.8,.6,0)),dot(p,float3(.48,.64,.6)));}
inline float fbm(Volume vol,float3 p,int layers=6,float persistence=.52f){
    float n=0.f,w=.57f;
    for(int i=0;i<layers;i++){n+=snoise(vol,p)*w;p=turn(p)*2.031f+23.9f;w*=persistence;}
    return n;
}
inline float3 turbulence(Volume vol,float3 p){
    float3 a=random4(vol,p).xyz-.5f;
    a+=(random4(vol,p*2.151f).xyz-.5f)*.5f;
    a+=(random4(vol,p*4.316f).xyz-.5f)*.25f;
    return a;
}
inline float2 corner(uint id){return float2(id&1,id>>1);}
inline float4 clip2D(float2 p){return float4((p/float2(960,504)-.5f)*float2(2,-2),0,1);}
