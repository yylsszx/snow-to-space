// Shared by Metal and C++. r is the setback at x=36, h is the paved
// elevation. Along a lane both the pavement and the axle follow its grade.
struct Haul {
    float r, incline, h, grade, width, unit;
};
#ifdef __METAL_VERSION__
constant
#else
constexpr
#endif
Haul roads[8]={
    {1527.86f,.063f,152.9f,-.041f,5.41f,.403f},
    {1480.56f,-.028f,146.24f,-.071f,5.97f,.428f},
    {1394.6f,-.017f,130.32f,-.018f,5.41f,.465f},
    {1347.1f,.054f,119.4f,.012f,6.17f,.511f},
    {1266.26f,-.016f,106.32f,-.009f,7.06f,.601f},
    {1188.5f,.049f,80.11f,-.02f,6.81f,.696f},
    {1109.4f,0.f,44.f,0.f,5.71f,.83f},
    {1023.2f,0.f,8.3f,.0f,4.61f,.887f}
};
inline float roadY(Haul a,float x){return -a.r+a.incline*(x-36.f);}
inline float roadZ(Haul a,float x){return a.h+a.grade*(x-36.f);}
inline float bendLane(float x){
    float d=clamp((-x-3.6f)/56.4f,0.f,1.f);
    return -33.76f*d*d*(3.f-2.f*d);
}
inline float bendGrade(float x){
    float d=clamp((-x-3.6f)/56.4f,0.f,1.f);
    return (6.f*33.76f/56.4f)*d*(1.f-d);
}

#ifdef __METAL_VERSION__
// Map surveyed cutting heights to the local units used by the rock and
// blowing snow procedures. No relative motion is applied to the sites.
inline float innerLevel(float r){
    // Three concentric terraces alternate with graded excavation slopes.
    float h=8.3f*saturate((r-1007.f)/11.3f);
    h+=18.68f*saturate((r-1028.2f)/34.1f);
    h+=17.02f*saturate((r-1073.81f)/29.57f);
    h+=27.7f*saturate((r-1115.7f)/50.4f);
    return h;
}
inline float4 works(float2 p){
    float x=clamp(p.x,-242.f,313.f),u=-p.y;
    float4 state=float4(1000,0,1,0);
    float z=0;
    float4 rows[8]={float4(1394,0,.403f,39.3f),float4(1316,0,.428f,39.9f),
                    float4(1185,0,.465f,38.6f),float4(1104,0,.511f,36.1f),
                    float4(1076,0,.601f,30),float4(1042,0,.696f,25),
                    float4(1014,0,.83f,15),float4(1005,0,.887f,9)};
    float r0=1000.f;
    for(int i=7;i>=0;i--){
        Haul a=roads[i];
        float r=-roadY(a,x)-(i==4?bendLane(x):0.f);
        float4 next=rows[i];
        next.y=roadZ(a,x);
        float f=saturate((u-r0)/max(.1f,r-r0));
        z=mix(z,next.y,ss(7.76f,max(8.f,r-r0-a.width-1.3f),u-r0));
        state=mix(state,next,f);
        r0=r;
    }
    float lipY=roadY(roads[4],x)+bendLane(x);
    float bend=ss(28.f,4.f,x)*ss(-123.f,-64.f,x);
    float banking=ss(34.f,7.61f,abs(lipY-p.y));
    z=mix(z,roadZ(roads[4],x)+.51f*ss(-11.f,-52.f,x),bend*banking);
    float radius=length(p);
    float inner=innerLevel(radius);
    float cut=ss(1116.f,1176.f,u+(x-36.f)*.045f);
    z=mix(inner,z,cut);
    // Pad for the inner crawler and the conveyor that carries its load.
    float body=ss(1406.f,1423.f,u)*ss(1456.f,1436.f,u);
    z=mix(z,139.77f+.023f*(x-63.f),body*ss(8.f,37.f,x)*ss(159.f,108.f,x));
    // Narrow groove under the second truss. Its outboard support takes
    // the conveyor onto the next shelf of the excavation.
    float spur=ss(71.f,97.f,x)*ss(145.f,121.f,x)*ss(1407.f,1418.f,u)*ss(1445.f,1433.f,u);
    z=mix(z,133.03f,spur);
    if(u>r0){
        float a=ss(0.f,51.f,u-r0);
        float w=u-1578.f;
        float v=x-40.f;
        float s=ss(-5.f,35.f,v);
        z=mix(z,159.77f+.005f*v,a);
        z+=.28f*s*ss(-4.f,29.f,w);
        z+=2.73f*ss(4.f,39.f,w);
        // Excavation shelf below the outer fixed conveyor, separate from
        // the rotating deck. The two crawlers are at different elevations.
        float ramp=ss(28.f,55.f,x)*ss(111.f,80.f,x)*ss(1537.f,1567.f,u)*ss(1603.f,1581.f,u);
        z=mix(z,153.91f,ramp);
        z-=1.87f*ss(27.f,34.f,x)*ss(57.f,46.f,x)*ss(1583.f,1598.f,u)*ss(1628.f,1607.f,u);
        z*=ss(1731.f,1652.f,u);
        float a1=saturate((u-r0)/max(1.f,1578.f-r0));
        state=mix(state,float4(1465.f,0,.333f,42.8f),a1);
        state.x+=2.37f*max(w,0.f);
    }
    return float4((p.x-state.w)/state.z,-state.x,z*ss(461.f,247.f,abs(p.x)),state.z);
}
inline float3 workDust(float3 p){
    float4 a=works(p.xy);
    float3 local=float3(a.xy,(p.z-a.z)/a.w);
    return mix(p,local,ss(-967.f,-1000.f,p.y));
}
#endif
