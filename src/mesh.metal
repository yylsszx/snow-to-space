struct Vertex { packed_float3 p,n;uint color,flags; };
struct Varying {float3 bary;float4 position [[position]]; float3 p;float3 n;float3 color [[flat]];uint mat [[flat]],group [[flat]];};
enum Finish { Steel=1, Zinc, Rock, Snow, Rubber, Window, Beacon, Frost, Tower, Wall, Ceramic, Reflector, Paint, Headlight, Sign, GroundShade, Brass, Casing, Shed, Deck };
using Depth=depth2d<float>;
inline float2 shaftLightCoord(float3 p){
    return (p.xy+float2(.843f,.196f)*p.z+float2(264,198))/float2(2776,2528)+.5f;
}
vertex float4 linerVS(device const Vertex *verts [[buffer(1)]],uint id [[vertex_id]]){
    float3 p=verts[id].p;
    return float4((shaftLightCoord(p)-.5f)*float2(2,-2),.951f+p.z/2500.f,1.f);
}
inline float shadowInWell(Depth liner,float3 p){
    if(p.x<218.f||p.z> -24.f||p.z< -1981.f)return 0.f;
    float2 uv=shaftLightCoord(p);
    constexpr sampler depthTap(coord::normalized,address::clamp_to_edge,filter::nearest);
    float shadow=0.f;
    float2 offset=float2(.21,0);
    for(int i=0;i<12;i++){
        float h=(liner.sample(depthTap,uv+offset/4096.f)-.951f)*2500.f;
        float dz=h-p.z;
        shadow+=ss(1.66f,5.87f,dz)*ss(1112.f,642.f,dz);
        offset=rot(normalize(offset)*(.511f+.132f*i),2.39996f);
    }
    return shadow/12.f*ss(218.f,671.f,p.x)*ss(-1891.f,-1148.f,p.z);
}
inline float2 lightSpace(float3 p,constant Frame &f){
    return (p.xy+float2(.848f,.196f)*(p.z-f.land.w)-f.land.xy)/f.land.z+.5f;
}
vertex float4 shadowVS(constant Frame& f [[buffer(0)]],device const Vertex* verts [[buffer(1)]],uint id [[vertex_id]]){
    Vertex v=verts[id];float4 model=f.model[v.flags>>8];
    float3 p=v.p;
    p.xy=rot(p.xy,model.w);
    p+=model.xyz;
    return float4((lightSpace(p,f)-.5f)*float2(2,-2),(p.z-f.land.w)/512.f+.5f,1.f);
}
inline float meshShadow(Depth depth,float3 p,constant Frame &f){
    float2 uv=lightSpace(p,f);
    float edge=ss(.5f,.46f,max(abs(uv.x-.5f),abs(uv.y-.5f)));
    if(edge<.001f || f.screen.z>=34.7f)return 0.f;
    constexpr sampler point(coord::normalized,address::clamp_to_edge,filter::nearest);
    float px=f.land.z/depth.get_width();
    float3 offset=float3(1,0,0);
    float occ=0.f;
    for(int j=0;j<12;j++){
        float2 d=offset.xy*sqrt(j+.15f);
        float h=(depth.sample(point,uv+d*(1.07f/float(depth.get_width())))-.5f)*512.f;
        occ+=ss(.6f*px,6.3f*px,h+f.land.w-p.z);
        offset.xy=rot(offset.xy,2.39996f);
    }
    return edge*occ/12.f;
}
vertex Varying geometryVS(constant Frame& f [[buffer(0)]],device const Vertex* verts [[buffer(1)]],uint id [[vertex_id]]){
    Vertex v=verts[id];
    float3 p=v.p,n=v.n;
    float4 model=f.model[v.flags>>8];
    if((v.flags>>8)>=31)p*=ss(22.f,24.7f,f.screen.z)*ss(52.f,49.31f,f.screen.z);
    p.xy=rot(p.xy,model.w);
    n.xy=rot(n.xy,model.w);
    p+=model.xyz;
    float3 delta=p-f.eye.xyz;
    bool closeSet=((v.flags>>8)==0 && p.y< -1740.f && p.z>60.f);
    if(closeSet)delta+=f.model[4].xyz;
    float z=dot(delta,f.look.xyz);
    float2 xy=float2(dot(delta,f.right.xyz),dot(delta,f.up.xyz))*f.eye.w/float2(480,252);
    if(closeSet){
        float3 l=f.model[5].xyz;
        z=delta.y*l.y-delta.z*l.x;
        xy=float2(delta.x,delta.y*l.x+delta.z*l.y)*l.z/float2(480,252);
    }
    xy+=f.jitter.xy*float2(-2,2)*z/f.screen.xy;
    Varying o;
    o.position=float4(xy,.13f,z);
    o.p=p; o.n=n;
    o.bary=float3(id%3==0,id%3==1,id%3==2);
    o.color=float3((v.color>>16)&255,(v.color>>8)&255,v.color&255)/255.f;
    o.mat=v.flags&255;o.group=v.flags>>8;
    return o;
}
constant uint glyphs[]={110729622,236019998,127436935,161061270,260630671,126400919,126378270,244967560,110729622,143165583,239354948,161085849,165526425,110754201,239354958,244968089,244967838,167745945,244947358,260630664,61440,17966152,0,39985703,252781636,110684566};
constant ushort stationLine[]={
    3,4,5,20,6,7,8,21,14,6,6,22,22,22,22,22,22,22,22,
    23,24,24,20,0,25,24,22,6,22,22,22,22,22,22,22,22,22,22,
    6,8,3,10,11,22,7,8,9,4,22,5,13,15,15,14,6,8,12,
    6,4,12,6,8,15,22,6,10,13,10,14,8,12,22,22,22,22,22,
    4,18,22,6,4,12,6,14,12,5,22,6,10,13,10,14,8,12,22
};
inline float inscription(float2 u,int line){
    if(any(u<0.f)||u.x>=19.f||u.y>=1.f)return 0.f;
    int col=int(fract(u.x)*5.f),row=6-int(u.y*7.f);
    if(col>3)return 0.f;
    return float((glyphs[stationLine[line*19+int(u.x)]]>>(row*4+3-col))&1u);
}
inline float roundedRect(float2 p,float2 halfSize,float r){
    float2 q=abs(p)-halfSize+r;
    return min(max(q.x,q.y),0.f)+length(max(q,0.f))-r;
}
inline float stencil(float2 p,float px){
    float2 a=p+float2(.072f,0);
    float gap=.0049f-abs(a.x);
    float zero=max(roundedRect(a,float2(.061,.099),.039f),-roundedRect(a,float2(.023,.063),.013f));
    zero=max(zero,gap);
    float2 b=p-float2(.074,0);
    b.y=abs(b.y)-.0478f;
    float arch=max(roundedRect(b,float2(.061,.052),.034),-roundedRect(b,float2(.025,.018),.014));
    arch=max(arch,min(-b.x-.007f,.011f-b.y));
    arch=min(arch,roundedRect(float2(b.x+.004f,b.y+.0478f),float2(.024f,.016f),.005f));
    arch=max(arch,.0032f-abs(b.x+.008f));
    float shape=min(zero,arch);
    return ss(px*.55f,-px*.55f,shape);
}
inline float inspectionStamp(float2 uv) {
    // Stencilled inspection marks on the windward side of selected panels.
    constexpr float3 marks[]={
        {-.2004f,.6141f,.144f},{.2151f,.6406f,-.024f},{-.331f,.3047f,.054f},
        {-.4929f,.0182f,-.017f},{-.8509f,.0337f,-.061f},{-.3046f,-.3034f,.096f},
        {-.9162f,-.347f,.065f},{.537f,.0389f,.104f},{.757f,.154f,.193f}};
    float ink=0.f;
    for(int j=0;j<9;j++){
        float2 q=rot(uv-marks[j].xy,-marks[j].z);
        if(abs(q.x)>.052f || abs(q.y)>.017f)continue;
        float2 grid=(q+float2(.042f,-.011f))/float2(.0077f,-.011f);
        float letters=inscription(grid,0)+inscription(grid-float2(0,1.17f),1);
        letters+=.37f*inscription(grid+float2(.23f,.07f),0)+.31f*inscription(grid-float2(.16f,1.11f),1);
        letters+=.19f*step(abs(q.x),.038f)*step(.003f,q.y);
        ink=max(ink,letters);
    }
    return saturate(ink);
}
inline float3 radome(Varying i,constant Frame& f,Volume vol){
    float3 radial=normalize(i.p-f.well.xyz);
    float3 toward=normalize(f.eye.xyz-f.model[4].xyz-i.p);
    float3 n=normalize(.31f*radial+.69f*i.n);
    float2 uv=float2(atan2(radial.x,-radial.y),asin(radial.z));
    float3 dir=normalize(float3(-.792f,-.047f,.541f));
    if(f.screen.z<12.f)dir=normalize(float3(-.33f,-.054f,.94f));
    if(f.screen.z>13.f)dir=normalize(float3(-.821f,-.004f,.491f));
    float3 pos=radial*12.f;
    float grime=fbm(vol,pos*1.17f,6,.621f);
    float frost=fbm(vol,pos*4.2f+6.31f,5,.612f);
    float smears=fbm(vol,pos*float3(11.6,11.6,1.5),4);
    float seamDist=min(i.bary.x,min(i.bary.y,i.bary.z));
    float edge=max(.002f,fwidth(seamDist));
    float raised=ss(.092f+edge*.52f,.036f-edge*.5f,seamDist);
    float join=ss(.025f+edge*.48f,.001f-edge*.42f,seamDist);
    float stain=.031f*grime+.018f*frost-.017f*abs(smears);
    float diffuse=dot(n,dir);
    float bright=ss(-.191f,.335f,diffuse);
    float3 side=float3(.23,.301,.341)+n.z*.128f;
    float3 white=float3(.641,.674,.686)+.059f*diffuse+.025f*n.z;
    float3 paint=mix(side,white,.852f*bright+.136f*saturate(diffuse));
    paint+=1.24f*stain+.131f*raised-.393f*join+.049f*ss(.8f,.91f,i.bary.z);
    paint+=.079f*ss(.617f,.974f,-radial.x)*(.79f+grime);
    paint*=i.color.r;
    paint+=.149f*ss(-.33f,-.62f,radial.z)*(.8f+.087f*grime);
    float px=length(fwidth(radial.xyz))*.707f;
    float2 label=uv-float2(.178f,.1153f)+float2(.0015f*grime,.0011f*frost);
    float ink=stencil(label,px);
    float micro=inscription((label-float2(-.13f,-.119f))/float2(.0227f,-.035f),0);
    micro+=inscription((label-float2(-.13f,-.164f))/float2(.022f,-.033f),1);
    float2 title=uv-(f.screen.z>13.f?float2(.54,-.143):float2(.264f,.019f));
    float2 lettering=f.screen.z>13.f?float2(.029f,-.046f):float2(.0284f,-.043f);
    micro+=inscription(title/lettering,2);
    micro+=inscription((title+float2(0,-lettering.y*1.26f))/lettering,f.screen.z>13.f?3:4);
    if(f.screen.z<13.f)ink=0.f;
    float2 tile=i.bary.xy;
    float serial=inscription((tile-float2(.19f,.4f))/float2(.041f,-.084f),0)*ss(.38f,.93f,hash(floor(i.n.xy*173.f)));
    if(f.screen.z>13.f)serial=inspectionStamp(uv);
    ink=max(ink,saturate(micro+.741f*serial)*ss(.034f,.0081f,px));
    float3 black=float3(.033,.058,.074)+.04f*bright+.021f*frost;
    paint=mix(paint,black,saturate(ink*(.968f+.107f*grime)));
    if(f.screen.z<13.f){
        paint=paint*.789f+float3(.122f,.135f,.144f);
        paint+=.081f*grime+.042f*smears+.019f*raised-.017f*join+.04f*stain;
        paint+=.132f*join-.079f*ss(.26f,.99f,radial.x);
        float scuff=ss(.019f,.317f,frost+.69f*grime+.46f*smears);
        paint=mix(paint,float3(.681,.712,.724)+.047f*smears,.179f*scuff);
        paint+=.049f*ss(.061f,-.369f,radial.z);
        paint*=1.f-.753f*saturate(micro);
    }
    if(f.screen.z>=13.f){
        // Broad diffuse key through the cloud deck, with a blue sky fill
        // in shadow. Keep a straight highlight on the near side of each rib.
        float3 panel=normalize(.183f*radial+.817f*i.n);
        float key=ss(-.211f,.763f,dot(panel,float3(-.924f,.056f,.419f)));
        float up=ss(.217f,.997f,panel.z);
        float bottom=ss(-.29f,-.557f,radial.z+.047f*grime);
        float3 fill=float3(.218f,.284f,.321f)+.078f*panel.z+.171f*up;
        float3 diffuseSky=float3(.638f,.659f,.661f)+.041f*panel.z;
        float3 dome=mix(fill,diffuseSky,key);
        float idTag=ss(.47f,.83f,hash(floor(i.n.xy*314.f)));
        float tilt=(dfdx(seamDist)+.51f*dfdy(seamDist))/edge;
        float embossed=ss(.082f+edge*.37f,.014f-edge*.49f,seamDist);
        float frostLine=ss(.161f,.417f,.69f*smears+.83f*grime+.41f*frost);
        float rim=pow(saturate(1.f-dot(radial,toward)),3.4f);
        dome+=.034f*grime+.018f*frost+.016f*smears+.033f*stain;
        dome+=.021f*idTag+.042f*(i.color.r-1.f);
        dome+=.021f*ss(.16f,.47f,i.bary.x)*ss(.56f,.03f,i.bary.z)*idTag;
        float edgeStress=ss(.43f,-.13f,radial.x)*ss(.97f,.521f,radial.z);
        float weld=pow(saturate(1.f-8.1f*abs(seamDist-.043f)),2.61f);
        // Uneven frost catches the sidelight on just the upwind edge.
        float sunset=ss(.6f,-.11f,radial.x)*ss(.95f,.27f,radial.z);
        float raisedEdge=ss(.181f,.006f,seamDist);
        float chipped=ss(.42f,.96f,1.09f*smears+.83f*frost+.36f*grime);
        float buried=ss(.311f,.797f,radial.z+.113f*smears)+.6f*ss(-.23f,-.537f,radial.z);
        float lip=ss(.21f,.87f,.36f*frostLine+.34f*sunset+.5f*idTag+.5f*tilt);
        float facetMix=1.f-.79f*min(1.f,buried+.61f*chipped);
        facetMix*=.51f+.49f*ss(-.711f,-.18f,radial.x);
        facetMix*=.33f+.67f*ss(.741f,.039f,radial.x);
        dome+=embossed*(.012f+.151f*tilt+.044f*bottom+.034f*lip)*facetMix;
        dome+=raisedEdge*(.017f*lip+.038f*smears-.026f)*facetMix;
        dome+=weld*(.023f*edgeStress+.036f*idTag-.031f*tilt);
        dome+=.012f*panel.z+.022f*g((radial.x+.11f)/.39f)*ss(-.17f,.51f,radial.z);
        dome-=.026f*ss(-.23f,-.66f,radial.x)*ss(.03f,.73f,radial.z);
        dome-=join*(.127f+.031f*tilt+.056f*edgeStress)*(.7f*facetMix+.3f);
        dome+=bottom*(.018f+.086f*ss(.46f,-.263f,radial.x)+.041f*frostLine);
        dome+=.012f*frostLine*key+.052f*rim;
        dome+=.027f*g((f.screen.z-21.66f)/.501f)*ss(-.17f,.69f,radial.z);
        dome+=float3(.036f,.029f,.019f)*g((f.screen.z-22.08f)/.461f)*ss(-.167f,.417f,radial.z);
        dome-=.017f*g((f.screen.z-22.84f)/.553f)*ss(-.08f,-.431f,radial.x);
        dome-=.018f*bottom;
        dome+=.042f*g((radial.x+.73f)/.216f)*g((radial.z-.537f)/.189f);
        dome-=.032f*up*ss(-.47f,.17f,radial.x);
        dome-=.023f*g((radial.z-.42f)/.224f)*ss(-.586f,-.174f,radial.x);
        dome-=.031f*ss(.22f,.53f,radial.x)*g((radial.z+.233f)/.231f);
        dome+=.028f*g((radial.x+.47f)/.13f)*g((radial.z+.134f)/.152f);
        dome-=.013f*ss(.17f,.65f,radial.z)*ss(22.4f,22.94f,f.screen.z);
        dome-=.024f*ss(.24f,.529f,radial.x)*ss(.54f,.003f,radial.z);
        float screenFog=ss(22.21f,20.54f,f.screen.z);
        dome+=float3(.039f,.036f,.032f)*screenFog+.017f*ss(21.91f,21.44f,f.screen.z);
        dome=mix(dome,float3(.563f,.594f,.62f),.27f*screenFog);
        float openSky=ss(-.413f,.427f,radial.z);
        float upwind=ss(-.696f,-.251f,radial.x)*ss(.823f,.591f,radial.x);
        float lift=ss(20.47f,21.71f,f.screen.z)*ss(23.43f,22.96f,f.screen.z);
        dome+=float3( .018f,.018f,.019f)*lift*upwind*(.561f+openSky);
        dome+=.016f*lift*ss(.089f,.346f,radial.x)*ss(.117f,.31f,radial.z);
        dome+=.047f*lift*ss(.27f,.637f,radial.x)*ss(.11f,-.17f,radial.z);
        dome+=.014f*lift*ss(-.74f,-.12f,radial.x)*ss(-.21f,.29f,radial.z)*ss(.12f,.37f,.56f*grime+.76f*frost);
        float through=ss(.13f,.312f,radial.x-.067f*frost);
        float bank=ss(.34f,.671f,radial.z-.79f*radial.x+.093f*grime);
        float scattered=ss(.043f,.473f,.137f*smears+.56f*frost+.71f*grime);
        float side=ss(.046f,.317f,radial.x)*ss(.49f,.17f,abs(radial.z));
        float kicked=ss(.19f,.53f,.92f*tilt+.319f*smears+.83f*frost+.91f*grime);
        float glaze=ss(.102f,.027f,seamDist+.032f*frost);
        float rib=ss(.164f,.079f,seamDist)*ss(.02f,.071f,seamDist);
        float flakes=ss(-.52f,.014f,grime+.38f*smears+.14f*frost+.34f*tilt);
        float sheltered=ss(.631f,.24f,radial.x)*ss(-.651f,-.28f,radial.x);
        float rime=.041f+.51f*sheltered*flakes*ss(-.443f,.43f,radial.z+.39f*grime-.29f*radial.x);
        rime+=.226f*ss(.34f,.81f,radial.x)*ss(.07f,.433f,radial.z+.36f*grime);
        rime+=.149f*ss(.431f,-.26f,radial.x)*ss(-.131f,-.391f,radial.z);
        dome+=rime*glaze*(.034f+.041f*kicked+.029f*frostLine+.081f*tilt)*(1.f-.81f*bank);
        dome+=.069f*rime*glaze*kicked*ss(-.76f,-.05f,radial.x)*ss(.081f,.274f,abs(tilt)+.38f*grime);
        dome+=rime*rib*((.101f+.086f*through)*kicked+.013f*scattered-.019f*idTag-.053f);
        dome-=.031f*ss(-.47f,-.23f,radial.x)*ss(.053f,.23f,radial.z)*ss(.67f,.23f,radial.z);
        dome+=.012f*frost-.047f*ss(.54f,.83f,radial.z);
        dome+=.021f*ss(.35f,.64f,radial.x)*ss(.66f,.041f,radial.z);
        float snowCover=ss(.093f,.66f,radial.z-.671f*radial.x+.096f*grime);
        float skim=ss(.36f,.863f,radial.x)*ss(.82f,.33f,radial.z);
        float3 whiteCeramic=float3(.714f,.724f,.721f)+.031f*smears+.022f*grime;
        dome=mix(dome,whiteCeramic,.526f*snowCover*(.681f+.421f*scattered));
        dome=mix(dome,float3(.249f,.306f,.342f)+.051f*grime+.019f*frost,.281f*skim+.127f*side);
        dome+=.019f*rim;
        dome-=.021f*ss(.711f,.048f,radial.z)*ss(-.447f,-.06f,radial.x)*ss(.84f,.421f,radial.x);
        float inkCoverage=ss(.04f,.116f,radial.x)*ss(.439f,.349f,radial.x);
        float3 stencilBlack=float3(.036f,.062f,.077f)+.037f*grime+.016f*frost+.051f*frostLine*raised;
        stencilBlack+=.027f*screenFog;
        dome=mix(dome,stencilBlack,saturate(ink*(.762f+.21f*inkCoverage)));
        dome=mix(dome,float3(.624f,.63f,.637f),.187f*ss(22.68f,23.28f,f.screen.z));
        return dome;
    }
    paint+=.084f*pow(saturate(1.f-dot(radial,toward)),3.9f);
    float lee=ss(14.f,18.f,f.screen.z)*ss(-.4f,.54f,radial.x);
    return paint-float3(.061,.052,.041)*lee*(1.f-saturate(ink));
}
fragment float4 geometryFS(Varying i [[stage_in]],constant Frame& f [[buffer(0)]],Volume vol [[texture(0)]],Depth depth [[texture(1)]]){
    float3 n=normalize(i.n),p=i.p;
    // Three flared service openings in the inward projecting western shops.
    if(i.group==0 && p.x< -550.f && p.z< -953.f && p.z> -1560.f){
        float a=atan2(p.x,p.y)*57.29578f;
        float gap=1000.f-length(p.xy);
        float h=-p.z;
        if(abs(a+60.11f+.0169f*gap)<1.21f+.021f*gap &&
           h>1321.f-2.57f*gap && h<1442.f-.49f*gap)discard_fragment();
        if(abs(a+128.42f)<2.04f && h>1211.f-.74f*gap && h<1481.f)discard_fragment();
        if(abs(a+119.92f+.016f*gap)<1.62f+.009f*gap &&
           h>1231.f-2.12f*gap && h<1424.f-1.53f*gap)discard_fragment();
    }
    float3 eyeVector=f.eye.xyz-p;
    if(i.group==0 && p.y< -1740.f && p.z>60.f)eyeVector-=f.model[4].xyz;
    float3 view=normalize(eyeVector);
    float dist=length(eyeVector);
    float3 c=i.color;
    float3 sunDir=normalize(float3(-.82,-.08,.69));
    float diffuse=saturate(dot(n,sunDir));
    float sky=.48f+.32f*n.z;
    float rough=fbm(vol,p*.29f,3,.63f);
    float accent=.22f*pow(saturate(dot(n,normalize(view+sunDir))),22.f);
    if(i.mat==Ceramic){
        if(p.z<f.well.z-.54f*f.well.w)discard_fragment();
        c=radome(i,f,vol);
    }
    else if(i.mat==Beacon) c*=i.group>=29?.944f:1.31f;
    else if(i.mat==Deck){
        float az=atan2(p.x,p.y)*57.29578f;
        float h=-p.z;
        float sun=upperSun(az,h);
        float overhead=ss(.14f,.91f,n.z);
        float front=saturate(dot(normalize(float3(-.843,-.196,1)),n));
        float3 cold=float3(.024,.039,.045);
        float grain=hash(floor(float2(az*5,h*.6f)))-.5f;
        float base=.163f+.132f*overhead+.109f*front+.106f*rough;
        float bounce=.095f*ss(40.f,46.5f,f.screen.z);
        float plain=base+sun*(.308f+.346f*front+.418f*overhead+bounce);
        c=c*plain*(.94f+.223f*rough+.076f*grain)+cold;
        c+=float3(.012,.014,.018)*ss(1041.f,74.f,h);
        c-=.021f*ss(861.f,1164.f,h);
        c+=.029f*sun;
        c+=.023f*sun*overhead*ss(92.f,480.f,h);
    }
    else if(i.mat==Casing||i.mat==Shed){
        float r=length(p.xy);
        float a=atan2(p.x,p.y);
        float x=a*985.f,h=-p.z;
        float3 light=normalize(float3(-.843,-.196,1));
        float top=ss(.01f,.87f,n.z);
        float face=dot(n,light);
        float east=ss(41.f,70.f,a*57.2958f)*ss(155.f,116.f,a*57.2958f);
        float sun=east*ss(1890.f,1206.f,h)*ss(319.f,655.f,p.x);
        float shine=pow(saturate(dot(normalize(view+light),n)),32.f);
        float2 u=float2(x,h);
        float stain=vn(u/float2(17.6f,64.f))-.5f;
        float crevice=vn(u/float2(2.3f,25.f))-.5f;
        float level=seam((h-45.f)/74.61f);
        float varnish=.189f*rough+.172f*stain+.141f*crevice;
        if(i.mat==Casing){
            float tone=hash(floor(u/float2(41.f,71.f)));
            float exposed=.107f+.026f*top+.027f*tone;
            float scale=saturate(.13f+1.33f*face);
            exposed+=sun*(.113f+.292f*scale+.086f*shine);
            float3 panels=float3(.944f,1.f,1.009f)*exposed;
            panels*=1.f+varnish+.46f*(c-.521f);
            if(level<.018f)panels+=.028f+sun*.132f;
            else if(level<.04f)panels*=.808f;
            if(seam(x/14.7f)<.062f)panels*=.874f;
            if(seam(x/77.f)<.014f)panels*=.641f;
            if(seam(h/11.4f)<.047f)panels+=.017f;
            float fluting=seam(x/5.33f);
            float etch=vn(u/float2(1.6f,13.4f))-.5f;
            if(fluting<.095f)panels*=.862f;
            panels+=sun*(.132f*etch+.116f*rough+.046f*crevice+.024f*step(.233f,fluting));
            c=panels*(1.f-.118f*ss(971.f,924.f,r));
            c+=sun*float3(.033,.027,.019)*ss(957.f,1171.f,h);
        }else{
            float lightness=saturate(.16f+1.04f*face);
            float base=.127f+.102f*top+.133f*rough;
            base+=sun*(.117f+.469f*lightness+.118f*shine+.004f*top);
            c=c*(1.f+varnish)*base;
            float panel=hash(floor(float2(x/6.7f,h/17.43f)));
            c+=float3(.036,.042,.048)+.019f*panel;
            float grille=step(.117f,seam(x/2.87f))*step(.19f,seam(h/5.61f));
            c+=.026f*grille*(.54f+sun);
            c+=.012f*sun*top;
            float shadow=ss(238.f,331.f,h)*ss(1187.f,1048.f,h)*sun;
            float weathering=hash(floor(float2(x/21.f,h/19.3f)));
            float stripe=seam(x/13.6f);
            float raised=ss(.11f,.015f,seam(h/8.07f));
            if(stripe<.091f||seam(x/43.2f)<.067f)c*=.872f;
            c*=1.f+sun*(.19f*(weathering-.5f)-.118f*shadow+.19f*stain);
            c+=sun*(.042f*raised+.112f*crevice+.023f);
            c*=1.f-.094f*shadow*ss(29.f,36.f,f.screen.z)*ss(42.f,37.5f,f.screen.z);
            c-=.032f*step(.94f,panel);
        }
        c+=float3(.017,.032,.041);
    }
    else if(i.mat==Brass){
        float sun=ss(451.f,924.f,p.x);
        float gleam=ss(.2f,.74f,dot(n,view));
        c*=.156f+.207f*gleam+(.173f+.331f*gleam)*sun;
        c+=float3(.057,.041,.016)*ss(382.f,734.f,p.x);
        c=c*(.94f+.257f*rough+.069f*step(.87f,seam(p.z/18.f)*2.f))+float3(.021,.033,.043);
    }
    else if(i.mat==Wall){
        // Keep near-side service structures behind the lip until the camera clears it.
        if(f.eye.y< -530.f && p.y< -792.f && p.z<0.f)discard_fragment();
        float lit=ss(.49f,.895f,p.x/1000.f)*ss(-2010.f,-1035.f,p.z);
        float direct=lit*diffuse;
        float density=ss(-1680.f,31.f,p.z);
        c=c*(.07f+.165f*sky*density+.435f*lit*sky+.69f*direct+accent*lit)*(.98f+rough*.51f);
        c+=float3(.034f,.06f,.072f)+lit*.018f;
        if(p.z>0.f){
            float patch=vn(p.xy*.21f)+.6f*rough;
            c+=float3(.08,.1,.11)*(.83f+n.z*.36f)+.16f*patch;
            if(n.z>.7f && seam(p.x/7.2f)<.08f)c-=.09f;
        }
        else{
            float2 p2=float2(atan2(p.x,p.y)*1000.f,-p.z);
            float balcony=ss(.12f,.05f,seam(p2.y/18.6f))*ss(.52f,.83f,vn(p2/float2(21,6)));
            c+=float3(.87f,.94f,.955f)*(.281f+.272f*lit)*balcony;
            c+=.062f*(.214f+rough)*step(.18f,seam(p2.x/5.06f));
            float hall=ss(952.f,889.f,length(p.xy))*ss(386.f,613.f,-p.z)*ss(1192.f,863.f,-p.z);
            float blade=ss(.69f,.23f,abs(n.z))*ss(.49f,.83f,-n.x);
            c+=float3(.046,.053,.056)*hall*(.253f+.29f*rough+.64f*lit);
            c*=1.f-.42f*hall*blade*ss(.153f,.297f,seam(p2.x/61.f));
            c+=float3(.167,.154,.136)*hall*ss(.19f,.81f,n.z)*lit;
        }
    }else{
        float occlusion=meshShadow(depth,p,f);
        float visible=1.f-occlusion;
        float3 dustPos=float3(p.xy,p.z*1.76f);
        float age=fbm(vol,dustPos*1.241f,4,.61f);
        float streak=fbm(vol,dustPos*float3(.22,.22,.041),4);
        float snow=ss(.183f,.557f,.541f*rough+age+.56f*streak)*saturate(n.z+.339f);
        if(i.mat==Rubber)snow*=.30f;
        if(i.group==29||i.group==30)snow*=.492f;
        c*=.937f+age*.284f+.231f*rough+.184f*streak;
        c=mix(c,float3(.721,.751,.766),.798f*snow);
        c*=sky*(.92f-.307f*occlusion)+visible*(.42f*diffuse+.917f*accent);
        if(i.mat==Window)c=float3(.073,.113,.128)+.35f*accent+rough*.044f;
        if(i.mat==Headlight)c=i.color*1.18f;
        else c+=float3(.016,.033,.043);
        if(f.screen.z>15.f&&p.z>71.f&&abs(p.y+1771.88f)<10.f)c=c*.832f+.031f+.087f*rough;
        if(p.z<78.1f&&p.z>70.7f&&p.y< -1761.f&&p.y> -1786.f){
            c+=.08f*streak+.09f*age;
            c-=.074f*ss(21.49f,20.34f,f.screen.z);
            c+=.041f*ss(20.46f,21.57f,f.screen.z)*ss(22.83f,22.14f,f.screen.z);
            c-=.074f*ss(-1775.f,-1768.f,p.y);
            c+=.058f*ss(-.19f,-.68f,n.x);
            float ribs=ss(73.1f,76.81f,p.z)*ss(-1784.f,-1778.f,p.y);
            float shadow=ss(-1777.9f,-1774.6f,p.y)*ss(9.f,5.f,p.x)*ss(-2.46f,.41f,p.x);
            c-=float3(.053f,.049f,.042f)*shadow;
            c+=.046f*ss(-.3f,-.73f,n.x)*ss(-1774.f,-1777.f,p.y);
            c+=.07f*ribs*age;
            c-=.091f*(.51f+ribs)*ss(.17f,.61f,n.x);
            c+=.083f*ss(9.51f,1.f,p.x)*ss(-.31f,-.91f,n.x)*ss(73.11f,75.32f,p.z);
        }
        if(i.group==0&&p.z>=78.1f&&p.z<79.7f&&abs(p.y+1771.88f)<9.f){
            c+=.066f*ss(77.94f,78.6f,p.z)*ss(.52f,.91f,n.z)+.081f*ss(-.43f,-.81f,n.x);
            c-=.036f*ss(78.61f,78.11f,p.z);
            c+=.081f*ss(78.61f,79.09f,p.z)*ss(.57f,-.31f,n.x);
            c+=.034f*age+.045f*rough;
        }
        if(i.group==0&&p.z>70.f&&p.z<79.7f&&abs(p.y+1771.88f)<9.f){
            c=mix(c,float3(.194f,.268f,.306f),ss(12.f,1.7f,p.x)*ss(-2.3f,4.7f,p.x)*.117f);
            c-=.073f*ss(1.f,6.f,p.x)*ss(-1773.f,-1777.31f,p.y)*ss(79.2f,78.1f,p.z);
            c-=.043f*ss(20.6f,21.66f,f.screen.z)*ss(79.4f,77.97f,p.z);
            float stain=fbm(vol,p*float3(.7f,.79f,4.6f),4,.63f);
            float icePatch=ss(.143f,.472f,stain+.86f*rough+.243f*age);
            float deckWind=ss(78.41f,78.93f,p.z);
            float glaze=ss(-1775.31f,-1778.43f,p.y)*ss(79.44f,79.f,p.z);
            c=mix(c,float3(.629f,.664f,.681f)+.141f*stain,icePatch*deckWind*.71f);
            c-=glaze*deckWind*(.097f+.146f*stain);
            c-=.107f*ss(79.31f,78.83f,p.z)*ss(78.26f,78.71f,p.z)*ss(-1.f,3.4f,p.x)*ss(-1771.f,-1775.f,p.y);
            c+=.093f*ss(.32f,.91f,n.z)*ss(77.61f,79.f,p.z)*ss(9.f,1.f,p.x);
        }
        if(i.group==29){
            p=float3(-74.f+(p.x-20.28f)/.333f,-1465.f+(p.y+1577.77f)/.372f,(p.z-160.25f)/.331f+29.6f);
        }else if(i.group==30){
            p=float3(45.35f+(p.x-63.39f)/.51f,-1205.8f+(p.y+1427.297f)/.533f,(p.z-139.96f)/.49f+28.f);
        }
        if((i.group==0||i.group>=29) && p.y > -1580.f && p.y < -1119.f && p.z>0.f){
            float worn=ss(.24f,.76f,rough+.76f*streak+.32f*age);
            float corner=ss(.39f,.97f,n.z);
            c=mix(c,c*.814f+float3(.028,.037,.039),.64f);
            c+=.051f*rough+.036f*age+.043f*streak;
            c+=worn*(.043f+.081f*corner);
            if(i.group>=29)c+=.041f*ss(49.f,22.f,p.z)-.007f*ss(74.f,113.f,p.z);
            if(i.group==30){
                c=c*.785f+.037f+.044f*ss(7.f,44.f,p.z)*corner;
                c+=.024f*ss(71.f,42.f,p.z)+.091f*ss(56.f,41.f,p.z)*ss(24.f,36.f,p.z)*corner;
                c-=.061f*ss(78.f,51.f,p.z);
                float streaks=fbm(vol,p*float3(.39f,.12f,.72f),4,.57f);
                float cover=ss(35.f,44.f,p.z)*ss(61.f,52.f,p.z)*corner;
                c=mix(c,float3(.212f,.267f,.297f)+.11f*streaks+.087f*age,.514f*cover);
                if(i.mat==Zinc)c+=.059f;
            }
            else if(i.group==29){
                c=mix(c,alloy(.161f),.163f*ss(8.f,81.f,p.z));
                float cutting=ss(-1518.f,-1541.f,p.y)*ss(77.f,62.f,p.z);
                c+=cutting*(.021f+.044f*ss(-.38f,.134f,age+.66f*streak)+.046f*max(0.f,n.z));
                c+=.003f*ss(43.f,106.f,p.z);
                float tower=ss(69.f,85.f,p.z);
                c=mix(c,c*.921f+float3(.005f,.010f,.011f),tower);
                c+=.158f*corner*tower;
                c-=.029f*tower;
                c+=.034f*ss(69.f,87.f,p.z)*ss(.13f,-.43f,n.x);
                c+=.041f*ss(63.f,69.f,p.z)*ss(78.f,70.f,p.z);
                c-=.053f*ss(-1526.f,-1550.f,p.y)*ss(68.f,69.f,p.z)*worn;
                if(i.mat==Zinc)c+=.066f;
                if(i.mat==Rubber&&p.z>67.f)c-=.039f;
                float fascia=ss(55.f,62.f,p.z)*ss(71.f,67.f,p.z)*ss(-1559.f,-1547.f,p.y);
                c+=fascia*(.013f+.11f*ss(.27f,.63f,i.color.r)+.041f*corner);
                float braced=ss(69.f,77.f,p.z)*ss(-.3f,.471f,n.x);
                c*=1.f-.097f*braced;
                float wornBrass=ss(.028f,.079f,i.color.r-i.color.b);
                c=mix(c,c*.716f+float3(.05f,.044f,.041f),wornBrass);
                c+=.038f*ss(.491f,.681f,i.color.r)*ss(-1523.f,-1546.f,p.y);
                float planking=ss(59.f,68.f,p.z)*ss(79.f,68.f,p.z)*ss(-1541.f,-1517.f,p.y);
                float scratched=fbm(vol,p*float3(.29f,.13f,.352f),4,.56f);
                c=mix(c,float3(.272,.319,.34)+.083f*scratched+.067f*rough,planking*.52f*corner);
                c+=.027f*tower+.027f*ss(73.f,41.f,p.z)*ss(-1538.f,-1488.f,p.y);
                c+=.096f*worn*planking*corner;
                c+=.077f*ss(-1504.f,-1523.f,p.y)*ss(83.f,59.f,p.z)*wornBrass;
            }
            c*=1.f-.209f*corner*ss(-1475.f,-1537.f,p.y);
        }
        if(i.group==28)c=mix(c*.91f,float3(.146f,.208f,.253f),.48f);
        if(p.y< -2695.f&&i.mat!=Rock&&i.mat!=Headlight){
            c=mix(c,float3(.202f,.267f,.307f),.611f);
            c+=.043f*rough+.091f*age;
            c+=float3(.041f,.028f,.014f)*ss(-576.17f,-575.47f,p.z);
            if(i.mat==Window)c*=.72f;
            if(i.mat==Zinc)c+=.073f*(.59f+.79f*rough);
            if(i.mat==Rubber)c=c*.91f+float3(.011,.012,.021);
            if(p.z< -576.21f)c=mix(c,float3(.184,.251,.288),.24f);
            c=mix(c,float3(.452,.488,.514),.176f*ss(-576.41f,-577.21f,p.z));
            c+=.029f*ss(-575.6f,-574.81f,p.z)-.014f*ss(-575.81f,-576.46f,p.z);
            c+=.014f*ss(19.f,13.f,p.x);
        }
        if(i.mat==Rock&&p.y< -2642.f){
            float fleck=fbm(vol,p*3.21f,5,.563f);
            float fleckSnow=ss(.493f,.803f,n.z+.78f*age+.52f*fleck);
            c=mix(float3(.132,.159,.179),float3(.56,.594,.604),.697f*fleckSnow)+.181f*fleck+.116f*age;
            c+=.051f*ss(-2712.f,-2702.f,p.y);
        }
        if(i.group>=24&&i.group<=27){
            c=mix(c,float3(.594,.644,.663),.34f);
            c+=.039f+.128f*ss(-.51f,-.93f,n.y)+.081f*age;
        }
        if(p.y> -2691.f&&p.y< -2660.f&&p.x< -18.f&&p.z< -568.f)
            c=mix(c,float3(.396,.458,.488),.31f*ss(-568.f,-576.f,p.z));
    }
    if(p.y< -2695.f&&p.x>12.f){
        if(i.mat==Headlight)c*=.714f;
        if(i.mat==Frost)c+=.047f;
        if(i.mat==Paint)c+=.047f+.056f*rough;
        float fume=ss(-575.08f,-576.21f,p.z)*ss(3.8f,4.5f,f.screen.z);
        c+=fume*float3(.037,.038,.041);
        if(i.mat==Rubber)c-=.023f;
        if(i.mat==Steel)c-=.019f;
        float age=fbm(vol,p*float3(1.15f,1.07f,1.98f),4,.527f);
        if(i.mat==Paint)c+=.027f*age;
        float grime=fbm(vol,p*float3(11.7f,7.8f,7.3f),4,.637f);
        float icing=ss(.18f,.481f,grime+.41f*rough+.42f*age+.29f*n.z);
        c+=.043f*icing+.019f*grime-.004f;
        if(p.x>18.8f&&p.z< -576.86f)c+=.042f*icing;
        if(i.mat==Window)c*=.81f;
        c=mix(c,float3(.281,.347,.389),.17f);
        c+=.024f*rough;
    }
    if(p.y< -2656.f&&p.x< -21.f&&p.z< -568.7f){
        c*=.691f;
        float post=ss(-27.4f,-21.52f,p.x);
        c+=.012f*post;
        c+=post*float3(.012,.021,.031)+.052f*rough-.008f;
        if(p.x< -25.01f)c+=.123f*rough;
        float mist=ss(-23.f,-27.f,p.x)*ss(-570.7f,-576.12f,p.z);
        c=mix(c,float3(.361,.411,.446)+.023f*rough,.51f*mist);
    }
    if(i.group>=31){
        float light=ss(.14f,.88f,n.z);
        c=mix(float3(.222,.276,.302),float3(.636,.685,.699),light)+.12f*rough;
        if(i.mat==Window||i.mat==Rubber)c*=.43f;
        if(i.mat==Beacon)c+=.218f;
        c*=1.f-.092f*ss(32.f,36.1f,f.screen.z);
        c=mix(c,float3(.21,.244,.267),ss(748.f,1823.f,dist)*.38f);
        c=mix(c,float3(.159,.206,.221),.56f*ss(33.5f,26.4f,f.screen.z));
        if(i.group==40||i.group==42)c+=.027f;
        if(i.group==43)c+=.072f;
        if(i.group==41)c-=.019f;
    }
    return float4(c,dist);
}
// Moving lamps are projected to the same sensor. The distance in the scene's
// fourth channel occludes the beam when steelwork or a nearer bluff intervenes.
struct SiteLight { float4 pos,axis,settings; };
struct LampQuad {
    float4 position [[position]];
    float2 delta;
    float4 axis [[flat]];
    float4 param [[flat]];
    float3 source [[flat]],path [[flat]];
};
inline float3 projectPoint(float3 q,constant Frame& f){
    float3 rel=q-f.eye.xyz;
    float z=dot(rel,f.look.xyz);
    float2 point=float2(dot(rel,f.right.xyz),-dot(rel,f.up.xyz));
    return float3(float2(480.f,252.f)+point*f.eye.w/max(.01f,z),z);
}
inline float4 dustAt(Volume wind,ViewRay r,float2 uv,float hit);
vertex LampQuad siteLightVS(constant Frame& f [[buffer(0)]],device const SiteLight* lights [[buffer(1)]],Volume wind [[texture(0)]],uint id [[vertex_id]],uint iid [[instance_id]]){
    SiteLight lamp=lights[iid];
    float t=f.screen.z;
    float4 model=f.model[uint(lamp.pos.w)];
    float3 src=lamp.pos.xyz,dir=lamp.axis.xyz;
    src.xy=rot(src.xy,model.w);src+=model.xyz;
    dir.xy=rot(dir.xy,model.w);
    float3 a=projectPoint(src,f),b=projectPoint(src+dir,f);
    float lengthPx=max(length(b.xy-a.xy),.47f*length(dir)*f.eye.w/max(1.f,a.z));
    float strength=lamp.axis.w;
    float kind=lamp.settings.z;
    float radius=lengthPx*(kind==2.f?1.6f:1.f);
    if(kind==4.f)radius=length(dir)*f.eye.w/max(.01f,a.z)*1.17f;
    float range=distance(src,f.eye.xyz);
    if(t>18.f && t<35.f && t>=lamp.settings.x && t<lamp.settings.y && range<1320.f){
        ViewRay path={f.eye.xyz,normalize(src-f.eye.xyz)};
        float fade=ss(18.f,20.2f,t)*ss(35.f,34.15f,t);
        float transmission=mix(1.f,dustAt(wind,path,a.xy/float2(960,504),range).w,fade);
        strength*=.138f+.862f*sqrt(transmission);
    }
    float diffuse=kind==0.f?ss(1121.f,241.f,range):ss(1180.f,266.f,range);
    float size=clamp(radius,1.7f,156.f);
    float2 d=(2.f*corner(id)-1.f)*size*1.35f;
    LampQuad o;
    o.position=clip2D(a.xy+d-f.jitter.xy*f.jitter.zw);
    o.source=src;o.path=dir;
    if(t<lamp.settings.x||t>=lamp.settings.y||a.z<.42f||b.z<.42f||range>1320.f||(kind==4.f&&(range>740.f||t<22.f)))
        o.position=float4(2,2,2,1);
    o.delta=d/size;
    o.axis=float4(normalize(b.xy-a.xy+1.e-5f),range,length(src+dir-f.eye.xyz)-range);
    o.param=float4(strength*diffuse*ss(.39f,1.8f,radius),kind,size,lamp.settings.w);
    return o;
}
// Wheel snow. Integrate only inside a small volume trailing the rear axle.
// Lighting reads the scene depth, so fine suspension arms can cut the plume.
inline float4 tyreDust(LampQuad i,float4 scene,constant Frame& f,Volume vol){
    float2 xy=i.position.xy*f.jitter.zw;
    ViewRay path=ray(xy,f);
    float3 rel=i.source-path.o;
    float t=f.screen.z;
    float span=length(i.path),inv=1.f/span;
    float mid=dot(rel,path.d)+.29f*dot(i.path,path.d);
    if(mid-span>scene.a)return 0.f;
    float3 side=normalize(float3(-i.path.y,i.path.x,0));
    float3 along=normalize(i.path);
    float3 ex=(mid*path.d-rel)*inv;
    float3 base=float3(dot(ex,along),dot(ex,side),ex.z);
    float3 walk=float3(dot(path.d,along),dot(path.d,side),path.d.z);
    float start=max(-.63f,-mid*inv);
    float stop=min(.69f,(scene.a-mid)*inv);
    if(stop<start)return 0.f;
    float scatter=0.f,dt=(stop-start)/9.f;
    float id=i.param.w;
    float dustSeed=39.f*id+7.3f*t;
    for(int j=0;j<9;j++){
        float3 p=base+walk*(start+(float(j)+.5f)*dt);
        float x=p.x;
        if(x<-.18f||x>1.36f||abs(p.y)>.9f||p.z<-.1f)continue;
        float3 w=p*float3(3.5,5.4,5.74)+float3(-1.42f*t,dustSeed*.071f,id*117.f);
        float h=fbm(vol,w,4,.612f);
        float drift=x*(.412f*id-.21f)+.05f*h;
        float z=p.z-.15f*x-.151f*h;
        float width=.124f+.264f*max(x,0.f);
        float trail=g((p.y+drift)/width)*g(z/(.089f+.197f*max(x,0.f)));
        float twin=g((abs(p.y+drift)-.131f)/.078f)*g(z/.137f);
        float shape=(trail+.52f*twin*g((x-.08f)/.341f))*ss(-.13f,.11f,x)*ss(1.24f,.031f,x);
        scatter+=shape*(.23f+1.247f*ss(-.22f,.372f,h))*dt;
    }
    float intensity=i.param.x*(.54f+.59f*id)*ss(22.f,24.1f,t);
    float density=1.f-exp(-scatter*(5.1f+.63f*ss(26.f,30.f,t))*intensity);
    float3 fog=float3(.54,.565,.568)+.09f*id+.068f*ss(31.f,199.f,i.source.x);
    return float4((fog-scene.rgb)*density,0);
}
fragment float4 siteLightFS(LampQuad i [[stage_in]],float4 scene [[color(0)]],constant Frame& f [[buffer(0)]],Volume vol [[texture(0)]]){
    if(i.param.y==4.f)return tyreDust(i,scene,f,vol);
    float2 d=i.delta;
    float r=length(d);
    float x=dot(d,i.axis.xy),y=dot(d,float2(i.axis.y,-i.axis.x));
    float z=i.axis.z+clamp(x,0.f,1.f)*i.axis.w;
    float blocker=max(2.3f,z*.015f);
    if(i.param.y==3.f)blocker*=3.65f;
    float visible=ss(-blocker,.277f*blocker,scene.a-z);
    if(visible<.001f)discard_fragment();
    float bright=i.param.x*visible,kind=i.param.y;
    if(kind==0.f)bright*=mix(.742f,.443f,ss(21.03f,22.47f,f.screen.z)*ss(28.14f,27.01f,f.screen.z));
    bright*=1.f-ss(113.f,121.f,z)*ss(23.45f,21.97f,f.screen.z);
    if(f.screen.z<10.f)bright*=.35f;
    float lens=g(r/.083f)*.29f+g(r/.31f)*.07f;
    if(kind==2.f){
        float pulse=.57f+.14f*cos(5.6f*f.screen.z+.63f*i.param.w);
        return float4(float3(1.f,.33f,.221f)*bright*pulse*(g(r/.132f)*.56f+g(r/.46f)*.35f),0);
    }
    if(kind==3.f){
        float core=g(r/.027f)*.29f+g(r/.097f)*.036f;
        float beam=ss(-.01f,.045f,x)*ss(1.f,.038f,x)*g(y/(.012f+.102f*max(x,0.f)));
        float scatter=ss(-.021f,.11f,x)*ss(1.1f,.03f,x)*g(y/(.052f+.261f*max(x,0.f)));
        return float4(float3(.946f,.971f,1.f)*bright*(core+beam*.139f+scatter*.018f),0);
    }
    float beam=ss(-.04f,.19f,x)*ss(1.2f,.22f,x)*g(y/(.074f+.256f*max(x,0.f)));
    float cone=ss(.37f,.06f,abs(y))*g((x-.28f)/.517f);
    float3 white=kind==0.f?float3(1.f,.852f,.624f):float3(.871f,.949f,.941f);
    float haze=kind==0.f?.287f:.269f;
    return float4(white*bright*(lens+beam*haze+.036f*cone),0);
}
