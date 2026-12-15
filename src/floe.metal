// Relief below the first break in the cumulus field. Distances use the
// same units as the rim. The crest turns north along the shelf.
inline float shelfRelief(float2 p,Volume vol){
    float3 b=float3(p*.0019f,13.2f);
    float3 s=turbulence(vol,b);
    float2 a=p+145.f*s.xy+41.f*turbulence(vol,b*3.4f).yz+17.f*turbulence(vol,b*9.f).xy;
    float2 q=rot(a-float2(5300,-2550),-1.03f);
    float3 streak=float3(q*float2(.0037f,.00194f),6.2f);
    float wrinkle=fbm(vol,streak+.681f*s,6,.637f);
    float shape=0;
#define ARETE(X,Y,h,w,v,r) {float2 e=rot(a-float2(X,Y),r);shape=max(shape,(h)-abs(e.x)*(w)-max(-e.y*(v),e.y*(v)*2.25f));}
    ARETE(4108,-1798,261,.77f,.17f,.33f)
    ARETE(4353,-2157,190,1.3f,.26f,.54f)
    ARETE(4528,-2532,221,1.4f,.29f,.54f)
    ARETE(4683,-2651,160,.81f,.35f,.75f)
    ARETE(5447,-1912,392,.762f,.196f,.85f)
    ARETE(5614,-1739,428,1.06f,.27f,1.07f)
    ARETE(5924,-1937,389,1.63f,.219f,1.03f)
    ARETE(5936,-2128,427,1.02f,.262f,1.22f)
    ARETE(6066,-2393,382,1.34f,.182f,1.49f)
    ARETE(5682,-2859,289,1.16f,.347f,.7f)
    ARETE(6263,-3064,204,1.01f,.214f,-.77f)
    ARETE(6478,-3078,297,.812f,.168f,-.59f)
    ARETE(6840,-2235,331,.87f,.183f,-.46f)
    ARETE(7448,-1638,373,.741f,.139f,-.09f)
    ARETE(8717,-725,376,1.161f,.138f,.67f)
    ARETE(3323,-3367,223,1.32f,.28f,.44f)
    ARETE(841,-3744,223,.55f,.32f,-.67f)
    ARETE(506,-3656,271,1.15f,.36f,-.57f)
    ARETE(424,-3111,249,1.19f,.12f,-.23f)
    ARETE(304,-2863,201,1.13f,.209f,-.24f)
    ARETE(-1495,-2117,176,.86f,.178f,-.39f)
    ARETE(-1713,-2421,292,1.21f,.243f,-.42f)
    ARETE(-5387,-123,316,1.05f,.192f,-.48f)
    ARETE(-5126,-836,276,.97f,.24f,-.48f)
    ARETE(-4443,-2914,247,.78f,.213f,.67f)
#undef ARETE
    return max(0.f,shape+ss(.38f,146.f,shape)*(35.f*s.z+63.f*wrinkle+22.f*fbm(vol,streak*4.28f,5)));
}
// Crevasses and a sliver of light on the windward rim. The coarse
// junctions are placed on the ice sheet, sub-pixel edges are turbulent.
inline float2 faultFloor(float2 p,Volume vol){
    float3 w=float3(.00267f*p,7.314f);
    float3 u=turbulence(vol,w);
    float3 curl=turbulence(vol,w*3.918f+u*.283f);
    float3 chisel=turbulence(vol,w*14.18f+curl*.31f);
    float2 q=p+122.f*u.xy+84.f*curl.yz+43.f*chisel.xz+17.f*turbulence(vol,w*46.1f).xy;
    float dist=6000.f;
    float signSide=1.f;
#define CUTLINE(X,Y,v,z) {float2 a=q-float2(X,Y),d=float2(v,z)-float2(X,Y);float2 b=a-d*saturate(dot(a,d)/dot(d,d));float k=length(b);if(k<dist){dist=k;signSide=sign(b.x+.37f*b.y);}}
    if(q.x>0.f){
        CUTLINE(2407,-4303,2144,-4581)
        CUTLINE(2144,-4581,2245,-4811)
        CUTLINE(2245,-4811,2081,-5211)
        CUTLINE(2081,-5211,1985,-6213)
        CUTLINE(2144,-4581,2889,-4903)
        CUTLINE(2889,-4903,3422,-4812)
        CUTLINE(3422,-4812,3993,-4811)
        CUTLINE(3993,-4811,4143,-4397)
        CUTLINE(4143,-4397,3739,-4024)
        CUTLINE(3739,-4024,4063,-3727)
        CUTLINE(849,-5749,788,-6307)
        CUTLINE(6846,-1436,7413,-1001)
        CUTLINE(7413,-1001,7657,-216)
        CUTLINE(7882,2838,8287,2478)
        CUTLINE(8287,2478,8631,1826)
        CUTLINE(11321,6593,12108,2422)
        CUTLINE(12466,-3271,12248,-4537)
        CUTLINE(12248,-4537,12565,-5655)
        CUTLINE(12565,-5655,11939,-6368)
        CUTLINE(11939,-6368,12534,-8588)
    }else{
        CUTLINE(-608,1105,-531,2258)
        CUTLINE(-3081,-4194,-3021,-3717)
        CUTLINE(-3021,-3717,-3333,-3374)
        CUTLINE(-3333,-3374,-3841,-3553)
        CUTLINE(-3841,-3553,-4244,-4182)
        CUTLINE(-4244,-4182,-4133,-4765)
        CUTLINE(-4133,-4765,-4812,-4537)
        CUTLINE(-4812,-4537,-4816,-5008)
        CUTLINE(-4816,-5008,-4981,-5543)
        CUTLINE(-4812,-4537,-4554,-3789)
        CUTLINE(-4554,-3789,-4702,-2714)
        CUTLINE(-4702,-2714,-5147,-2414)
        CUTLINE(-5147,-2414,-5192,-1823)
        CUTLINE(-5886,-631,-6042,231)
        CUTLINE(-6042,231,-5873,1163)
        CUTLINE(-5873,1163,-6686,1471)
        CUTLINE(-6686,1471,-7516,2443)
        CUTLINE(-7516,2443,-8243,2297)
        CUTLINE(-8243,2297,-8743,1866)
        CUTLINE(-8743,1866,-8913,2507)
        CUTLINE(-8913,2507,-8719,3914)
        CUTLINE(-8743,1866,-8718,1013)
        CUTLINE(-8718,1013,-8438,484)
        CUTLINE(-8438,484,-8967,339)
        CUTLINE(-8967,339,-9345,-1002)
        CUTLINE(-9345,-1002,-10398,-2597)
        CUTLINE(-8967,339,-9089,1792)
        CUTLINE(-9089,1792,-8963,2325)
        CUTLINE(-10536,5531,-9114,3843)
    }
#undef CUTLINE
    float strength=saturate(.78f+.4f*curl.z+.26f*u.z+.62f*chisel.y);
    float width=12.8f+5.8f*u.z+7.3f*curl.x+7.4f*strength;
    float bright=g((dist*signSide-width*1.14f)/(width*.818f))*(.691f+.751f*strength);
    float deep=g(dist/(width*.76f))+.28f*g(dist/(width*1.96f));
    return float2(deep,bright)*strength;
}
