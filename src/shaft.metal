// Concentric concrete liner, decks, braces, freight lifts and wall lighting.
struct ViewRay {float3 o,d;};
inline ViewRay ray(float2 pixelCoord,constant Frame& f){
    float3 d=normalize(f.eye.w*f.look.xyz+(pixelCoord.x-480.f)*f.right.xyz+(252.f-pixelCoord.y)*f.up.xyz);
    return {f.eye.xyz,d};
}
inline ViewRay approachRay(float2 uv,constant Frame& f){
    float3 l=f.model[5].xyz;
    float3 d=float3(uv.x-480.f,l.y*l.z+(252.f-uv.y)*l.x,-l.x*l.z+(252.f-uv.y)*l.y);
    return {f.eye.xyz-f.model[4].xyz,normalize(d)};
}
inline float cylinder(float radius,float a,float b,float c){
    return (-b+sqrt(max(0.f,b*b-a*(c-radius*radius))))/max(a,.0000001f);
}
inline float3 alloy(float L){
    return float3(.024f,.042f,.048f)+float3(.963f,1.018f,1.035f)*L;
}
// A bay has ten storeys and an expansion joint. The deeper wall is stepped;
// first galleries give way to smooth castings, then to the receiving docks.
inline float landingDepth(float a){
    float bottom=863.f;
    if(a< -116.f)bottom=1087.f;
    else if(a< -97.1f)bottom=842.f;
    else if(a< -72.5f)bottom=538.f;
    else if(a< -61.f)bottom=759.f;
    else if(a< -45.83f)bottom=911.f;
    else if(a< -30.83f)bottom=781.f;
    else if(a< -6.8f)bottom=711.f;
    else if(a< 7.f)bottom=1018.f;
    else if(a< 22.4f)bottom=719.f;
    else if(a< 30.4f)bottom=867.f;
    else if(a< 39.6f)bottom=1049.f;
    else if(a< 58.7f)bottom=1274.f;
    else if(a< 65.f)bottom=923.f;
    else if(a< 74.6f)bottom=655.f;
    else if(a< 99.91f)bottom=502.f;
    else if(a< 113.f)bottom=856.f;
    else bottom=984.f;
    return bottom+27.f*hash1(floor(a*.38f))-14.f;
}
inline float upperSun(float a,float h){
    float slope=ss(293.f,1296.f,h);
    float start=31.5f+6.3f*slope;
    return ss(start,start+30.f-14.f*slope,a)*ss(148.f,117.f,a);
}
inline float3 rimCasting(float a,float x,float z){
    float texture=.077f*(vn(float2(x*.033f,z*.03f))-.5f)+.062f*(vn(float2(x*.691f,z*.867f))-.5f);
    float slate=hash1(floor(x/15.1f))-.5f;
    float lum=.209f+.172f*ss(21.f,87.f,a)+texture+.057f*slate;
    if(z<42.f)lum+=.061f;
    if(seam(x/15.1f)<.041f)lum*=.78f;
    if(seam(x/91.f)<.019f)lum*=.48f;
    if(z<16.f||abs(z-43.f)<2.7f)lum*=.42f;
    if(abs(z-41.f)<1.21f)lum+=.073f;
    if(z>63.f)lum*=.733f;
    return alloy(lum);
}
inline float3 shuttering(float a,float x,float z,float sun,float grain){
    float u=x*1.f/67.f;
    float seamH=(z-15.f)/72.f;
    float2 coord=float2(x,z);
    float strip=vn(coord/float2(2.21f,36.f))-.5f;
    float area=hash(floor(float2(u,seamH)))-.5f;
    float stain=vn(coord/float2(49.f,119.f))-.5f;
    float L=.099f+.018f*area+.024f*stain+.012f*strip+.035f*grain;
    L+=sun*(.309f+.101f*grain+.081f*area+.106f*stain+.139f*strip);
    float brace=seam(seamH);
    if(brace<.018f)L+=.036f+.137f*sun;
    else if(brace<.048f)L*=.85f;
    if(seam(u)<.009f||seam((x+21.f)/177.f)<.008f)L*=.644f;
    if(seam(u+.051f)<.012f)L+=.058f*sun;
    if(seam((z-7.f)/24.f)<.041f)L+=.029f;
    if(seam(x/178.f)<.03f&&seam(seamH*.5f)<.43f)L*=.71f;
    return alloy(L);
}
inline float3 wall(ViewRay ray,float plane,float t,constant Frame& f,Volume vol,thread float &hit){
    float3 ro=ray.o,rd=ray.d;
    float a=dot(rd.xy,rd.xy), b=dot(ro.xy,rd.xy), c=dot(ro.xy,ro.xy);
    float back=cylinder(1000.f,a,b,c);
    hit=back;
    float zBack=-ro.z-back*rd.z;
    if(zBack>2625.f)return float3(.048,.071,.081);
    float inner=cylinder(992.52f,a,b,c);
    float3 q=ro+rd*inner;
    float phi=atan2(q.x,q.y);
    float az=phi*57.2957795f;
    float x=phi*992.52f;
    float h=-q.z;
    float2 uv=float2(x,h);
    float grain=vn(uv*.633f)+.577f*vn(uv*1.63f)-.79f;
    float face=landingDepth(az);
    float sun=upperSun(az,h);
    if(h>face){
        float strip=ss(64.f,71.f,az)*ss(150.f,112.f,az);
        float shield=strip*ss(2113.f,1391.f,zBack);
        float3 wall=shuttering(az,x,zBack,shield,grain);
        wall+=ss(38.f,55.f,az)*ss(72.f,55.f,az)*ss(1602.f,1247.f,zBack)*.072f;
        return mix(wall,float3(.041,.064,.077),ss(1696.f,2311.f,h));
    }
    if(h<69.f||inner<plane){
        if(inner>plane)hit=inner;
        return rimCasting(az,x,max(0.f,h));
    }
    float root=70.48f+10.88f*sq(q.x/992.52f);
    float bay=floor((h-root+12.37f)/189.16f);
    float zLocal=h-root-bay*189.16f;
    float level=clamp(floor(zLocal/18.241f+.5f),0.f,9.f);
    float dy=zLocal-level*18.241f;
    float tierId=level+10.f*bay;
    float k=floor(x/73.31f+.5f);
    float u=x-73.31f*k;
    float rnd=hash(float2(k,tierId));
    float module=hash(float2(k,bay));
    float paint=hash(floor(uv/float2(18.71f,7.3f)));
    float detail=vn(uv/float2(19,3));
    float rib=hash1(k);
    float bright=1.f-step(.2f,fract(.5f*level));
    float noon=ss(459.f,81.f,h);
    float L=.044f+.024f*module+.012f*rnd+.018f*grain;
    if(abs(u)>28.f&&paint>.41f)L+=.018f;
    L+=(.014f+.047f*detail+.052f*paint)*sun;
    // Ducts, toothed door edges, vents, shadowed interiors.
    if(abs(u)<24.f && dy> -6.f && dy<6.f && paint>.661f){
        L+=.036f+.057f*sun-.029f*step(.34f,seam(x*.211f));
        hit=mix(inner,back,.56f);
    }
    if(seam((x+4.1f)/27.f)<.034f)L*=.4f;
    float slat=ss(.173f,.072f,seam((h-.023f*x)/4.6f));
    L+=slat*(.021f+.061f*sun);
    // Radial depth of each landing is resolved along the ray. A grazing view
    // sees the roof behind the fascia, a downward view sees nearly all of it.
    float next=dy>0.f?(level==9.f?24.99f:18.241f):0.f;
    float rise=(next-dy);
    float dDown=rise/max(.0001f,-rd.z);
    float color=.924f+.127f*paint+.212f*grain;
    float beamH=bright>0.f?2.97f:1.66f;
    float glass=0;
    if(inner+dDown<back && rnd>.018f) {
        hit=inner+dDown;
        float depth=length((ro+rd*hit).xy)-992.52f;
        float major=dy>0.f?1.f-bright:bright;
        float shelves=ss(86.f,267.f,h)*ss(866.f,517.f,h);
        float goods=hash(floor(float2(x/11.4f,tierId+step(0.f,dy))));
        L=.067f+.075f*major+.032f*detail+.011f*goods;
        L+=sun*(.068f+.184f*major+.053f*detail+.037f*goods);
        if(seam(depth*.5f)<.14f)L+=.027f+.062f*sun;
        if(depth>.85f&&depth<5.f&&goods<.36f&&shelves>.42f)L*=.641f;
        if(depth<1.5f)L+=.037f+.13f*sun;
        if(seam(x/8.1f)<.073f)L*=.69f;
        if(goods>.981f && depth<3.4f)glass=.421f;
    }
    if(dy>=-1.04f && dy<beamH-1.04f){
        hit=inner;
        L=.055f+.081f*bright+.017f*detail+.009f*paint;
        L+=sun*(.041f+.157f*bright+.051f*detail);
        if(dy<-.13f)L+=.069f+.257f*bright*sun+.063f*bright;
        if(rnd<.055f)L*=.592f;
        if(level==0.f && rnd<.26f)L*=.661f;
    }
    // Triangle side bracing and column clusters.
    bool strut=abs(u)<1.04f||(rib>.79f&&abs(abs(u)-5.1f)<.82f);
    bool cross=abs(abs(u)*.477f-abs(dy))<.88f && (rnd<.31f || module<.24f);
    if(cross||strut){
        L=(.088f+.029f*module+.186f*sun)*(.73f+.623f*paint);
        if(strut && abs(u)<.43f)L+=.042f+.109f*sun;
        hit=inner;
    }
    if(rnd>.83f && dy> -3.9f && dy< -1.6f && abs(u+17.f)<10.f){
        L=.117f+.068f*detail+.117f*sun;
        if(rnd>.961f && abs(u+17.f)<5.f)glass+=.584f;
        hit=inner;
    }
    if(abs(dy+.59f)<.73f && rnd>.787f && abs(u-10.f)<7.4f)glass+=.482f;
    if(abs(u+34.f)<.76f&&rnd>.51f)L=.153f+.129f*sun;
    L*=color;
    float viewDown=ss(36.1f,43.8f,t);
    L+=sun*(viewDown*.061f+.011f);
    float skip=hash(float2(floor((x+4.f)/29.f),tierId*.31f));
    if(dy> -4.f&&dy< -1.21f&&skip>.907f && abs(u-7.3f)>12.f)
        glass+=.217f+.189f*step(.19f,seam(x/7.f));
    if(abs(u)>34.7f && rib>.47f)L*=.492f;
    L+=.028f*.5f*(paint+detail);
    L*=.97f+.112f*noon;
    return alloy(L)+float3(.77,.913,1.f)*glass;
}
