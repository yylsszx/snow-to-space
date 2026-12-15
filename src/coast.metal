// Kilo-units of the same 3D chart as the drilling site. The earth's centre
// and radius are fixed. Camera pose follows the oblique bundle adjustment.
constant float3 earthO=float3(.8559f,58.962f,-949.170032f);
constant float earthR=951.f;
constant float2 sunSlope=float2(-1.11f,.498f);
inline float capBank(float2 p,float2 o,float2 r){
    float2 d=(p-o)/r;
    return exp(-dot(d,d));
}
inline float seaZ(float2 xy,float h){
    float2 d=xy-earthO.xy;
    float len=earthR+h;
    return earthO.z+sqrt(max(1.f,len*len-dot(d,d)));
}
inline float3 clusterPoint(float2 q,float h){
    float2 d=q;
    for(int k=0;k<3;k++)d=q+sunSlope*(seaZ(d,h)-.872f);
    return float3(d,seaZ(d,h));
}
inline float3 deckLocation(float3 p){
    float2 q=p.xy-sunSlope*(p.z-.872f)+float2(0,12);
    float2 beyond=max(0.f,abs(q)-11.5f);
    float2 d=min(abs(q),11.5f)+(sqrt(1.f+1.2f*beyond)-1.f)/.6f;
    float h=length(p-earthO)-earthR;
    return float3(.5f+sign(q)*d/56.f,((h-.094f)/.026f+.5f)/64.f);
}
inline float3 capCluster(float2 p,Volume vol){
    float3 v=float3(p*.331f,46.21f);
    float3 large=turbulence(vol,v);
    float3 small=turbulence(vol,v*3.51f+large*.426f);
    float2 q=p+.361f*large.xy+.19f*small.xz;
    float x=p.x,y=p.y;
    float d=length(p);
    float taper=ss(-14.f,-42.f,p.y);
    float3 layer=shelfColumn(q);
    float3 u=float3(rot(p,.878f)*float2(.417f,.781f),8.141f);
    float field=fbm(vol,u+.31f*large,5,.519f);
    float haze=fbm(vol,v*.346f+large*.46f,4,.524f);
    float2 drift=q+1.104f*large.xy+.371f*small.xy;
    float median=1.21f-.0174f*min(30.f,d)+.096f*haze;
    float mass=ss(8.5f,16.f,d)*(.194f+.68f*field+.217f*large.y+.431f*haze);
    float front=.827f*capBank(drift,float2(1.7,-8.14),float2(2.07,2.08));
    float topWind=ss(-9.96f,-12.62f,y+.194f*x+1.11f*large.y)*ss(-16.59f,-13.f,y+.114f*x);
    front+=.394f*topWind;
    front+=.66f*capBank(drift,float2(-8.3,-8.6),float2(3.4,1.94));
    front+=.51f*capBank(drift,float2(-17,-15),float2(4.81,1.42));
    front+=.541f*capBank(drift,float2(14,-8.87),float2(3.14,1.89));
    front+=.537f*capBank(drift,float2(15.37,-15.64),float2(4.3,6.23));
    float far=ss(14.f,36.f,d);
    float sheet=.261f+.341f*far+.94f*haze+.45f*large.x+.18f*field;
    float clear=capBank(drift,float2(6.58,-8.73),float2(3.9,3.33));
    clear+=.649f*capBank(q,float2(13.2,-2.1),float2(3.1,4.24));
    clear+=.871f*capBank(drift,float2(-6.08,-25.3),float2(4.41,2.07));
    clear+=.731f*capBank(drift,float2(18.5,-22.78),float2(5.31,4.917));
    float temp=ss(5.48f,9.56f,d)*max(0.f,max(mass,sheet*far)*.46f+front+.297f*field);
    float cover=.69f*layer.x+.407f*min(temp,1.f);
    cover=max(cover,.78f*temp);
    cover*=1.f-.898f*ss(.24f,.87f,clear);
    cover+=ss(-28.f,-57.f,y)*(.13f+.28f*haze);
    float inlet=.61f*capBank(drift,float2(-2.42,-8.77),float2(2.561,2.061));
    inlet+=.76f*capBank(drift,float2(9.3,-16.13),float2(4.12,1.28));
    inlet+=.78f*capBank(drift,float2(15.3,-4.6),float2(2.34,3.34));
    inlet+=.87f*capBank(q,float2(4.38,-2.4),float2(1.61,4.1));
    cover*=1.f-.82f*ss(.181f,.756f,inlet);
    cover*=1.f-.21f*ss(-3.5f,-8.f,y);
    float a=ss(.056f,.751f,layer.x);
    float h=mix(median,layer.y,a);
    float radius=mix(.346f+.62f*far,layer.z,a);
    return float3(saturate(cover),h,radius);
}
inline float capLiquid(float2 p,float h,float3 l,Volume vol){
    if(l.x<.046f || abs(l.y-h)>.58f)return 0;
    float size=clamp((l.z-.33f)*1.25f,0.f,1.f);
    float3 w=float3(rot(p,.673f)*float2(1.278f,.936f),h*2.67f)+float3(6.312f,13.04f,1.73f);
    float3 bend=turbulence(vol,w*.814f);
    float3 q=w+.476f*bend+.243f*turbulence(vol,w*3.22f+.31f*bend);
    float fold=fbm(vol,q*.947f,4,.56f);
    float fine=fbm(vol,q*2.65f+8.243f,4,.567f);
    float crown=0;
    float3 z=q*3.51f+.29f*bend;
    float weight=.573f;
    for(int j=0;j<4;j++){
        float4 sample=random4(vol,z);
        float cell=.336f-abs((sample.x-.485f)*1.783f+(sample.y-.477f)*.717f);
        crown+=cell*weight;
        weight*=.571f;
        z=turn(z)*2.1813f+42.148f+.45f*sample.ywz;
    }
    float iz=(h-l.y)/(.075f+.016f*size+.029f*l.x);
    float shape=g(iz-.661f*fold-.272f*bend.y);
    float ice=.88f*l.x*shape+.817f*fold+.52f*fine+.793f*crown+.347f*bend.x;
    float drops=ss(.058f,.488f,l.x)*ss(.397f,.827f,ice)*ss(.043f,.493f,shape);
    return drops*(.47f+.529f*l.x);
}
kernel void stratus(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],
                    uint2 id [[thread_position_in_grid]]){
    float2 q=((float2(id)+.5f)/float(dst.get_width())-.5f)*56.f;
    float2 far=max(0.f,abs(q)-11.5f);
    q+=sign(q)*far*far*.3f-float2(0,12);
    float2 p=clusterPoint(q,1.f).xy;
    float3 body=capCluster(p,vol);
    float3 low=capCluster(clusterPoint(q,.673f).xy,vol);
    float3 high=capCluster(clusterPoint(q,1.249f).xy,vol);
    float2 mid=clusterPoint(q,.407f).xy;
    float2 base=lowCloudCell(mid*1000.f);
    float d=length(mid);
    float vapor=0;
    for(int k=63;k>=0;k--){
        float h=.094f+.026f*float(k);
        float3 pt=clusterPoint(q,h);
        float3 cloud=h<1.f?mix(low,body,ss(.67f,.99f,h)):mix(body,high,ss(1.f,1.25f,h));
        float amount=capLiquid(pt.xy,h,cloud,vol)*ss(1.716f,1.478f,h);
        if(d<9.11f&&h<.682f){
            float3 cell=float3(base.x,.378f-.006f*pt.y,.241f);
            float drizzle=capLiquid(pt.xy*1.371f,h,cell,vol);
            amount=max(amount,drizzle*ss(.679f,.481f,h));
        }
        float shadow=exp(-vapor-amount*.257f);
        dst.write(float4(amount,shadow,0,1),uint3(id,k));
        vapor+=amount*.517f;
    }
}
inline float3 polarSea(float3 pos,Volume vol){
    float2 p=pos.xy;
    float3 v=float3(p*.277f,19.313f);
    float3 wave=turbulence(vol,v*.721f);
    float3 curl=turbulence(vol,v*2.11f+.416f*wave);
    float ice=fbm(vol,v*.53f+wave*.451f,6,.536f);
    float3 band=float3(rot(p,.71f)*float2(.921f,1.37f),41.93f)+wave*.481f+curl*.241f;
    float fold=fbm(vol,band*1.43f,6,.541f);
    float iceShelf=.67f+.571f*ice+.47f*wave.z+.071f*fold;
    iceShelf-=.581f*capBank(p+wave.xy*1.73f,float2(6.27,-8.9),float2(4.17,2.81));
    iceShelf-=.787f*capBank(p+wave.xy*1.5f,float2(-5.37,-25.3),float2(4.17,3.81));
    float rim=ss(11.f,5.f,length(p));
    float block=ss(.034f,.726f,iceShelf);
    float3 dark=float3(.039,.109,.152);
    float3 iceColor=float3(.261,.329,.361)+.054f*ice+.07f*fold+.029f*curl.z;
    float3 color=mix(dark,iceColor,block);
    float3 edge=float3(p*.621f,3.491f)+curl*.373f+wave*.534f;
    float frost=fbm(vol,edge*2.1f,7,.615f);
    color+=block*(.093f*ss(.107f,.351f,frost+.427f*ice)+.036f*frost);
    color+=.061f*rim;
    return color;
}
// Ruffled, very shallow marine stratus on top of the pack. At this height
// each patch is a relief of only a few tens of units.
inline float marineRelief(float3 w,float filter,Volume vol){
    float gain=.52f;
    float height=0;
    for(int i=0;i<6;i++){
        float4 v=random4(vol,w);
        float ridge=.33f-abs(1.61f*(v.x-.5f)+.823f*(v.y-.5f));
        height+=gain*(ridge+(v.z-.5f)*1.13f);
        gain*=.693f*ss(1.019f,.31f,filter);
        w=turn(w)*2.083f+.28f*v.ywz+14.342f;
        filter*=2.083f;
    }
    return height;
}
inline float3 ruffledIce(float3 water,float3 pt,float footprint,Volume vol){
    float2 xy=pt.xy;
    float r=length(xy);
    float3 big=float3(xy*.291f,15.746f);
    float3 fold=turbulence(vol,big*1.519f);
    float3 d=big+1.137f*fold+.37f*turbulence(vol,big*2.93f+.41f*fold);
    float swirl=fbm(vol,d*.563f+float3(0,21.739,0),5,.591f);
    float2 q=xy+1.94f*fold.xy+float2(.537f,.851f)*swirl+.436f*turbulence(vol,big*3.9f+.37f*fold).yz;
    float2 along=rot(q,.41f);
    float field=fbm(vol,float3(along*float2(.37f,.883f),44.741f),5,.584f);
    float bank=ss(.031f,.573f,swirl+field*.41f+fold.y*.3f);
    float thin=ss(-3.83f,-7.23f,xy.y)*ss(-46.f,-32.f,xy.y);
    float cloud=.071f+.591f*field+.483f*swirl+.262f*fold.y;
    float2 a=rot(q-float2(.53,-8.342),-.43f);
    float curl=capBank(a,float2(0,0),float2(1.22f,1.914f));
    float2 b=rot(q-float2(5.511,-8.663),.11f);
    float voids=capBank(b,float2(0,0),float2(4.17,2.43));
    voids+=.476f*capBank(q,float2(-2.82,-9.08),float2(1.97,1.35));
    voids+=.936f*capBank(q,float2(-4.77,-25.17),float2(5.98,1.51));
    voids+=.646f*capBank(q,float2(8.341,-15.673),float2(4.14,1.607));
    voids+=.877f*capBank(q,float2(10.341,-3.173),float2(5.674,2.094));
    voids+=.671f*capBank(q,float2(11.68,1.7),float2(4.268,2.234));
    voids+=.97f*capBank(q,float2(17.8,-21.91),float2(4.11,2.977));
    float whitecap=ss(5.f,14.f,r)*(1.f-.856f*ss(.11f,.783f,voids));
    cloud+=thin*(.058f+.119f*fold.z)+.854f*curl;
    cloud+=.274f*capBank(q,float2(-10.62,-18.8),float2(4.343,2.791));
    cloud+=.397f*capBank(q,float2(4.37,-29.57),float2(1.294,3.7));
    float intensity=ss(.009f,.462f,cloud)*whitecap;
    float3 small=float3(xy*float2(2.74f,2.183f),5.423f);
    float3 f=small+1.32f*fold+.76f*turbulence(vol,small*.52f)+.256f*turbulence(vol,small*2.193f);
    float filter=footprint*3.06f;
    float h=marineRelief(f,filter,vol);
    float offset=max(.038f,.682f*filter);
    float k=marineRelief(f+float3(-.93f,.28f,.076f)*offset,filter,vol);
    float m=marineRelief(f+float3(-.371f,.209f,.04f),filter,vol);
    float shape=.47f*ss(-.071f,.092f,h-k)+.36f*ss(-.121f,.192f,h-m)+.17f*ss(-.18f,.117f,h);
    float mask=ss(-.167f,.143f,h+.11f*field+.31f*intensity-.171f);
    float3 top=mix(float3(.091,.184,.218),float3(.836,.852,.873),shape);
    float3 sea=water*(1.f-.37f*ss(.173f,.743f,voids));
    float near=ss(56.f,28.f,r);
    sea+=float3(.09,.12,.138)*whitecap*(.19f+bank+.24f*field);
    sea+=.247f*curl;
    float3 c=mix(sea,top,.83f*intensity*mask);
    float front=ss(-9.58f,-12.61f,q.y+.137f*q.x+swirl)*ss(-16.31f,-13.39f,q.y+.143f*q.x+swirl);
    front+=.944f*capBank(q,float2(-9.96,-8.31),float2(4.92,2.913));
    front+=.89f*capBank(q,float2(16.418,-17.81),float2(3.811,6.63));
    c+=float3(.109,.118,.127)*saturate(front);
    return mix(water,c,near);
}
// Loose crowns along the Antarctic front. Their attachment points are
// specified on the sphere so the sheet rolls under the viewpoint.
inline float3 overcast(float3 base,float3 pos,float t,Volume vol){
    float2 p=pos.xy;
    float3 v=float3(p*.61f,21.24f);
    float3 wide=turbulence(vol,v*.624f);
    float3 eddy=turbulence(vol,1.84f*v+.37f*wide);
    float2 q=p+.693f*wide.xy+.274f*eddy.xy;
    float diffuse=fbm(vol,float3(rot(q,.293f)*float2(.523,.614),13.721f)+wide,6,.534f);
    float3 small=float3(rot(q,.541f)*float2(2.343f,3.216f),25.131f)+1.13f*eddy;
    float3 chip=turbulence(vol,small*1.791f+wide*.48f);
    float snow=fbm(vol,small+.21f*chip,5,.631f);
    float3 rise=small*.512f+wide*.693f;
    float lit=fbm(vol,rise,5,.557f);
    float shade=fbm(vol,rise+float3(-.29,.07,.05),5,.557f);
    float rim=ss(-.144f,.271f,lit-shade+.301f*snow+.176f*chip.x);
    float2 b=q+.163f*chip.xy+.24f*float2(snow,lit);
    float bank=0;
#define FILAMENT(X,Y,W,H,A) {float2 z=rot(b-float2(X,Y),A)/float2(W,H);bank=max(bank,exp(-dot(z,z)));}
    FILAMENT(-8.21,3.73,.83,1.64,.384)
    FILAMENT(-7.44,2.36,1.22,.936,-.145)
    FILAMENT(-6.72,.75,1.16,.713,.46)
    FILAMENT(-5.81,-1.14,1.18,.531,.51)
    FILAMENT(-5.46,-2.44,1.01,.497,.613)
    FILAMENT(-10.83,-.431,1.246,1.001,.67)
    FILAMENT(-9.43,-5.41,3.17,.839,.513)
    FILAMENT(-12.34,-6.78,1.78,1.074,.53)
    FILAMENT(-8.41,-8.73,3.62,1.741,.37)
    FILAMENT(-10.917,-10.253,1.81,2.1,.73)
    FILAMENT(-.326,-7.534,1.083,.498,-.37)
    FILAMENT(.618,-8.118,1.13,.574,.18)
    FILAMENT(.81,-8.71,1.51,.753,.38)
    FILAMENT(1.27,-9.28,1.637,.483,.574)
    FILAMENT(1.73,-9.813,1.479,.323,.54)
    FILAMENT(4.89,-5.427,1.068,.491,-.39)
    FILAMENT(8.13,-8.16,1.46,.861,-.34)
    FILAMENT(9.94,-9.53,2.51,1.14,-.917)
    FILAMENT(11.26,-8.136,3.647,1.148,-.511)
    FILAMENT(15.151,-6.82,2.96,1.143,-.513)
    FILAMENT(13.21,-1.297,2.92,.388,.71)
    FILAMENT(7.843,-3.951,2.748,.47,.174)
    FILAMENT(9.837,-4.643,1.841,.542,.193)
    FILAMENT(7.244,-11.931,3.423,.682,.053)
    FILAMENT(5.12,-12.534,4.184,.619,.056)
    FILAMENT(-1.438,-11.75,4.371,.557,.109)
    FILAMENT(-3.632,-13.98,2.284,.781,.274)
    FILAMENT(-9.971,-16.426,1.873,.976,.62)
    FILAMENT(4.854,-19.11,2.993,.827,.032)
    FILAMENT(9.813,-24.373,2.294,1.72,-1.163)
#undef FILAMENT
    float plume=ss(.031f,.881f,bank+.181f*diffuse+.29f*lit+.161f*snow)*ss(.016f,.51f,bank);
    float veil=ss(-.13f,.31f,bank+.19f*diffuse+.11f*wide.z);
    float fringe=.061f*ss(-.03f,.291f,snow);
    float3 color=mix(float3(.369,.446,.477),float3(.689,.714,.726),rim)+.16f*lit+.169f*snow;
    float bright=capBank(q,float2(.149,-8.239),float2(1.86,1.774));
    color+=.073f*bright;
    float3 sky=mix(base,color,.585f*plume);
    sky+=bank*(.029f*veil+.224f*fringe);
    return mix(base,sky,ss(55.363f,54.731f,t));
}
// Lower arc and violet upper volume of the first curtain. Heights are
// radial. The luminous foot remains fixed relative to the ice shelf.
inline float3 polarDawn(float3 eye,float3 ray,float b,float delta,float t,Volume vol){
    float3 value=0.f;
    float brightness=ss(52.953f,53.571f,t)*ss(55.07f,54.325f,t);
    if(brightness<=0.f)return value;
    for(int j=0;j<27;j++){
        float h=3.35f+float(j)*.311f;
        float k=-b-sqrt(max(1.f,delta+h*(2.f*earthR+h)));
        float2 p=(eye+ray*k).xy;
        float3 wind=float3(.427f*p.x,.111f*h,9.58f+.119f*t);
        float3 wav=turbulence(vol,wind);
        float x=p.x+.31f*wav.z;
        float bend=.111f*x+.073f*x*x*ss(6.2f,1.7f,abs(x));
        float line=p.y+12.14f+bend+.23f*wav.y+.17f*wav.z;
        float core=ss(3.75f,1.89f,abs(x-4.1f))+.48f*ss(8.3f,2.9f,abs(x-10.f));
        float skirt=g((h-4.15f)/.41f)*g(line/1.14f);
        float ribs=.53f+.31f*cos(8.3f*x+.37f*wav.x)+.26f*wav.x;
        float trace=g((h-4.93f)/1.331f)*g(line/.634f)*core;
        float shell=ss(4.7f,6.05f,h)*ss(11.64f,9.04f,h);
        float w=h-7.3f;
        float axis=x-.71f*w-.468f;
        float redLine=p.y+11.631f+.39f*w-.168f*x+.23f*wav.z;
        float emission=shell*g(redLine/2.18f)*g(axis/3.57f);
        float sharp=shell*g((redLine+.604f)/.913f)*g((axis-.73f)/1.14f);
        float tail=g((h-6.1f)/.82f)*g((x+1.23f)/1.94f)*g((p.y+12.21f)/1.59f);
        value+=float3(.009,.036,.043)*skirt*core;
        value+=(float3(.013,.011,.016)*ribs+float3(.001,.004,.003))*trace;
        value+=float3(.0113,.0052,.0058)*emission*(.931f+.314f*wav.x);
        value+=float3(.0096,.0061,.0064)*sharp;
        value+=float3(.011,.027,.024)*tail;
    }
    return value*brightness*.716f;
}
// Layers on the ocean side of the Antarctic front. The broad lines of
// convergence curve across the pack. Each rolls into fine crosswind billows.
inline float rollCap(float2 p,float2 center,float2 size,float slope){
    float2 d=p-center;
    float y=d.y+slope*d.x;
    return g(d.x/size.x)*g(y/(size.y*(1.f+.31f*ss(.07f,.95f,y/size.y))));
}
inline float stormSystem(float2 p){
    float2 q=p;
    q.y+=.33f*sin(p.x*.331f+.21f*p.y)+.71f*sin(p.x*.144f+3.7f);
    float a=rollCap(q,float2(-13.3,-32.8),float2(9.9,1.11),.36f);
    a+=.78f*rollCap(q,float2(-2.7,-31.5),float2(6.24,1.7),.52f);
    a+=.96f*rollCap(q,float2(8.1,-34.92),float2(13.8,1.68),.08f);
    a+=.83f*rollCap(q,float2(18.2,-28.43),float2(5.71,1.52),-.43f);
    a+=1.16f*rollCap(q,float2(11.61,-39.46),float2(14.13,1.94),-.031f);
    a+=.97f*rollCap(q,float2(1.98,-42.81),float2(3.71,.57),.31f);
    a+=.68f*rollCap(q,float2(-3.26,-37.64),float2(10.4,.69),.093f);
    a+=1.12f*rollCap(q,float2(-14.64,-44.31),float2(12.42,1.27),-.063f);
    a+=.97f*rollCap(q,float2(-3.88,-47.53),float2(9.23,1.92),.24f);
    a+=1.23f*rollCap(q,float2(.9,-49.23),float2(9.41,.91),.32f);
    a+=.98f*rollCap(q,float2(6.38,-60.92),float2(7.28,1.95),.26f);
    a+=1.01f*rollCap(q,float2(21.52,-64.39),float2(9.01,3.16),-.23f);
    a+=.81f*rollCap(q,float2(-14.85,-58.68),float2(13.42,1.76),.153f);
    a+=.79f*rollCap(q,float2(-3.49,-69.68),float2(14.26,1.94),.12f);
    a+=1.32f*rollCap(q,float2(-5.7,-75.44),float2(9.43,1.64),.31f);
    a+=1.29f*rollCap(q,float2(.1,-79.25),float2(13.66,1.44),.342f);
    a+=1.13f*rollCap(q,float2(-2.4,-84.14),float2(11.41,1.88),.277f);
    a+=.73f*rollCap(q,float2(6.26,-88.76),float2(5.74,1.27),.33f);
    a+=1.08f*rollCap(q,float2(22.39,-76.69),float2(11.86,2.11),.328f);
    a-=.87f*rollCap(q,float2(-1.11,-56.14),float2(6.57,1.84),.324f);
    a-=.72f*rollCap(q,float2(12.9,-65.88),float2(5.73,3.94),.161f);
    a-=1.08f*rollCap(q,float2(-6.48,-93.32),float2(17.74,3.37),.292f);
    a-=.78f*rollCap(q,float2(19.61,-91.83),float2(8.25,4.71),.37f);
    return a;
}
inline float3 stormShelf(float3 v,float step,Volume vol){
    float2 p=v.xy;
    float3 wind=float3(p*float2(.095,.138),55.743f);
    float3 shear=turbulence(vol,wind);
    float3 push=turbulence(vol,wind*2.74f+1.19f*shear);
    float3 rough=turbulence(vol,wind*7.124f+shear+push*.37f);
    float2 q=p+shear.xy*float2(4.11,2.32)+push.yz*float2(1.33,.859)+rough.xy*.431f;
    float lift=stormSystem(q);
    float2 belt=rot(q,.238f);
    float3 narrow=float3(belt*float2(.227,.451),28.174f);
    float cloud=fbm(vol,narrow*.44f+push*.421f,6,.553f);
    float front=fbm(vol,narrow+1.35f*shear+.541f*rough,5,.571f);
    float ripples=fbm(vol,narrow*float3(1.133,4.123,1)+.742f*push+.371f*rough,5,.567f);
    float broad=.539f*cloud+.534f*front+.244f*ripples+.173f*push.y;
    float plume=.863f*lift+broad;
    float3 detail=float3(rot(p,.288f)*float2(1.23,2.87),12.498f)+shear*1.97f+1.93f*push+.831f*rough;
    float edge=marineRelief(detail,step*2.32f,vol);
    float side=marineRelief(detail+float3(-.31,.671,.071),step*2.32f,vol);
    float slope=ss(-.202f,.234f,edge-side);
    float light=.227f*slope+.231f*ss(-.17f,.21f,edge)+.382f*ss(-.68f,.51f,ripples)+.096f;
    float cover=ss(-.088f,.832f,plume+.194f*edge);
    float tint=ss(-.628f,.524f,plume);
    float3 clear=mix(float3(.014,.091,.133),float3(.202,.314,.358),tint);
    float3 top=mix(float3(.174,.303,.341),float3(.574,.651,.682),light);
    float3 c=mix(clear,top,cover*.831f)+.051f*cloud+.023f*ripples;
    float hollow=rollCap(q,float2(12.1,-58.94),float2(10.1,4.31),.186f);
    hollow+=.61f*rollCap(q,float2(-3.61,-54.19),float2(12.16,2.1),.26f);
    hollow+=.71f*rollCap(q,float2(-8.93,-34.85),float2(5.5,2.43),.29f);
    float lane=rollCap(q,float2(-2.51,-95.4),float2(9.71,6.12),.37f);
    c=mix(c,float3(.009,.066,.103)+.038f*front,saturate(.967f*hollow));
    c+=float3(.027,.048,.039)*lane;
    return max(0.f,c);
}
inline float3 coastalWeather(float2 pix,constant Frame& f,Volume vol,Volume air){
    float t=f.screen.z;
    float2 st=pix-float2(480,252);
    float3 eye=f.shoreOrigin.xyz;
    float3 ray=normalize(f.shoreW.xyz*f.shoreOrigin.w+st.x*f.shoreU.xyz+st.y*f.shoreV.xyz);
    float3 oc=eye-earthO;
    float b=dot(oc,ray);
    float delta=b*b-(dot(oc,oc)-earthR*earthR);
    float end=-b-sqrt(max(0.f,delta));
    float begin=-b-sqrt(max(0.f,delta+2.f*earthR*1.723f+2.97f));
    float3 ground=eye+ray*end;
    float baseHeight=.771f+.281f*ss(-23.f,-11.f,ground.y);
    float3 sheet=eye+ray*(-b-sqrt(max(.001f,delta+2.f*earthR*baseHeight+baseHeight*baseHeight)));
    float3 water=polarSea(sheet,vol);
    float pressure=ss(-20.5f,-36.6f,sheet.y)*ss(54.95f,55.52f,t);
    if(length(sheet.xy)<56.f)water=ruffledIce(water,sheet,end/f.shoreOrigin.w,vol);
    if(pressure>0.f){
        float3 storm=stormShelf(sheet,end/f.shoreOrigin.w,vol);
        float3 mid=mix(float3(.251,.332,.391),water,.46f);
        float weight=.74f+.223f*ss(-35.f,-62.f,sheet.y);
        water=mix(water,mix(mid,storm,weight),pressure);
    }
    if(end<begin || delta< -2096.f)return float3(.534,.613,.676);
    float fade=ss(57.531f,55.683f,t);
    float tr=1.f;
    float3 sum=0.f;
    int samples=f.screen.w>=11.f?68:f.screen.w>=5.f?51:36;
    float stepSize=min((end-begin)/float(samples),.43f);
    float seed=hash(floor(pix*f.screen.xy/float2(960.f,504.f))+.3131f);
    for(int k=0;k<samples;k++){
        float3 p=eye+ray*(begin+stepSize*(float(k)+.183f+.62f*seed));
        float3 uvw=deckLocation(p);
        float2 airMass=air.sample(linearClamp,uvw).xy;
        float density=airMass.x;
        if(density<.001f)continue;
        float edge=max(abs(uvw.x-.5f),abs(uvw.y-.5f));
        float alpha=ss(.494f,.416f,edge);
        float3 bright=float3(.873,.881,.889);
        float3 shade=float3(.209,.264,.312);
        float3 sun=mix(shade,bright,airMass.y);
        float cap=ss(8.41f,16.3f,length(p.xy));
        float thickness=mix(5.43f,3.548f,cap)*(1.f-.513f*ss(-21.6f,-44.f,p.y));
        float low=ss(.7f,.415f,uvw.z)*ss(8.f,3.f,length(p.xy));
        thickness+=3.21f*low;
        thickness*=1.f-.77f*pressure;
        float depth=1.f-exp(-thickness*stepSize*alpha*density);
        sum+=sun*(tr*depth);
        tr*=1.f-depth;
        if(tr<.0033f)break;
    }
    float direct=air.sample(linearClamp,deckLocation(ground)).g;
    float3 fog=float3(.572,.654,.701);
    float3 c=sum+tr*water*(.828f+.172f*direct);
    c=mix(c,fog,.104f+.093f*ss(15.f,89.f,end));
    c*=.58f+.42f*fade;
    c*=1.f-.308f*ss(55.59f,56.25f,t)*ss(23.f,571.f,pix.x+pix.y-320.f);
    c+=float3(.043,.056,.059)*ss(88.f,29.f,end)*ss(55.27f,54.31f,t);
    c+=float3(.027,.028,.017)*g((t-53.57f)/.344f)*ss(736.f,288.f,pix.x);
    float2 point=sheet.xy;
    float3 mist=turbulence(vol,float3(point*.341f,17.39f));
    float2 warped=point+1.52f*mist.xy;
    float bow=capBank(warped,float2(-8.63,-8.21),float2(5.617,3.998));
    float spire=capBank(warped,float2(11.19,-8.75),float2(3.721,3.417));
    float plate=capBank(warped,float2(15.3,-4.29),float2(3.834,2.268));
    float waterway=capBank(warped,float2(4.1,-8.92),float2(2.89,2.164));
    float lead=capBank(warped,float2(9.61,-3.7),float2(4.136,2.391));
    float haze=ss(55.48f,54.81f,t);
    float3 mouth=float3(.121,.258,.301)+.063f*mist.z;
    c=mix(c,mouth,saturate(.729f*waterway+.651f*lead)*haze);
    c+=float3(.124,.109,.088)*bow*haze;
    c+=float3(.049,.057,.061)*spire*haze;
    c+=float3(.039,.042,.039)*plate*haze;
    float shine=ss(54.5f,54.f,t)*ss(41.f,269.f,pix.y)*ss(421.f,83.f,pix.x);
    c-=float3(.037,.041,.039)*shine;
    c+=float3(.116,.106,.083)*g((t-54.07f)/.672f)*ss(127.f,11.f,pix.y)*ss(664.f,218.f,pix.x);
    c+=float3(-.009,.001,.008)*ss(53.56f,54.41f,t)*ss(55.81f,55.21f,t);
    float3 high=eye+ray*(-b-sqrt(max(1.f,delta+2.f*earthR*1.287f+1.656f)));
    c=overcast(c,high,t,vol);
    c+=polarDawn(eye,ray,b,delta,t,vol);
    // Dark trench beyond the sunlit cumulus and ice rendered over the
    // adjacent high shelf. The wind scatters the rim along the ground.
    float slit=ss(1.56f,3.826f,warped.x)*ss(10.31f,8.21f,warped.x);
    float shelfSlit=slit*g((warped.y+9.4f+.081f*warped.x)/1.87f);
    float peak=capBank(warped,float2(.413,-8.55),float2(1.621,1.692));
    float cap=capBank(warped,float2(-2.11,-10.16),float2(1.94,1.47));
    float tip=capBank(warped,float2(6.03,-5.11),float2(1.192,.424));
    float line=capBank(warped,float2(14.23,-19.15),float2(7.986,3.811));
    float finger=capBank(warped,float2(10.1,-20.74),float2(3.341,1.987));
    float inlet=capBank(warped,float2(6.89,-21.67),float2(2.86,2.041));
    float runoff=capBank(warped,float2(-7.613,-7.29),float2(2.26,3.23));
    float3 field=float3(point*float2(1.221,2.011),4.537f);
    float v=fbm(vol,field+mist*.73f,6,.61f);
    float shift=ss(55.39f,54.96f,t);
    c-=float3(.057,.042,.05)*shelfSlit*shift;
    c+=float3(.049,.042,.023)*peak*(1.f+.42f*v)*shift;
    c-=float3(.122,.096,.082)*cap*shift;
    c+=float3(.131,.121,.091)*tip*shift;
    c+=float3(.033,.042,.039)*(line*.811f+.348f*finger+.394f*inlet)*(.81f+.271f*v)*shift;
    c+=float3(.062,.042,.029)*runoff*shift;
    c-=float3(.041,.038,.029)*g((t-54.251f)/.406f)*ss(.55f,.737f,pix.y/504.f);
    c-=.044f*ss(53.36f,53.79f,t)*ss(54.61f,54.07f,t)*ss(136.f,273.f,pix.y)*ss(763.f,272.f,pix.x);
    c+=.093f*ss(52.98f,53.34f,t)*ss(54.41f,53.92f,t)*ss(186.f,14.f,pix.y)*ss(396.f,10.f,pix.x);
    c-=.037f*g((t-54.3f)/.714f);
    float lee=capBank(warped,float2(-6.97,-14.71),float2(3.288,3.662));
    float windShelf=capBank(warped,float2(-12.94,-19.27),float2(3.767,4.411));
    float west=capBank(warped,float2(-9.092,-25.176),float2(4.437,2.115));
    float shadowed=capBank(warped,float2(7.278,-29.489),float2(6.928,6.64));
    float frontal=capBank(warped,float2(9.392,-20.65),float2(3.984,2.17));
    c+=(.067f*lee+.093f*windShelf+.101f*west+.092f*frontal-.064f*shadowed)*(.821f+.412f*v)*ss(55.661f,55.26f,t);
    c+=.042f*g((t-55.526f)/.414f)*ss(143.f,388.f,pix.y);
    c*=1.f-.102f*ss(55.66f,56.08f,t)*ss(56.63f,56.24f,t)*ss(456.f,721.f,pix.x);
    c+=float3(.027,.056,.049)*ss(56.41f,56.87f,t)*ss(58.08f,57.54f,t)*ss(531.f,748.f,pix.x);
    c+=float3(.041,.047,.04)*ss(56.1f,57.f,t)*ss(57.61f,57.33f,t);
    return c;
}
