// Polar space. The same frame transforms the surface, atmosphere and jets.
inline float3 toView(float3 p,float3 a){
    p.xy=rot(p.xy,a.z);
    p.xz=rot(p.xz,-a.x);
    p.xy=rot(p.xy,a.y);
    return p;
}
inline float3 polar(float3 p,float3 a){
    p.xy=rot(p.xy,-a.y);
    p.xz=rot(p.xz,a.x);
    p.xy=rot(p.xy,-a.z);
    return p;
}
inline float2 project(float3 p,float4 globe){
    return globe.xy+(p.xy*float2(1,-1))*(globe.z*sqrt(globe.w*globe.w-1.f)/max(.05f,globe.w-p.z));
}
inline float3 stars(float2 pix, float t,Volume vol){
    float3 col=float3(.036f,.036f,.037f);
    col+=.003f*fbm(vol,float3(pix*.003f,.4f),4);
    float2 p=pix;
    p.x+=125.f*exp(clamp((66.f-t)*.79f,-5.f,2.f));
    for(int i=0;i<3;i++){
        float2 u=p/(21.f+i*16.4f)+17.f*i;
        float2 cell=floor(u);
        float2 a=float2(hash(cell),hash(cell+7.83f));
        float x=hash(cell+1.23f);
        float2 delta=(fract(u)-.15f-.7f*a)*(21.f+i*16.4f);
        float b=.18f+x*x*x*.73f;
        col+=float3(.84f,.93f,1.f)*(.153f+i*.178f)*b*ss(.73f,.92f,x)*g(length(delta)/(.43f+.14f*i));
    }
    return col;
}
// Homography of the celestial sphere at infinity, evaluated at shutter time.
// The world chart is centred at the optical axis of the final view.
inline float3 distantSky(float2 pix,constant Frame& f){
    float4 a=f.model[16],b=f.model[17];
    float2 q=pix-float2(480,252);
    float2 p=q/480.f;
    float2 sky=(q+float2(a.x+dot(a.yz,p),a.w+dot(b.xy,p)))/(1.f+dot(b.zw,p)/480.f);
    float t=f.screen.z;
    float vignette=ss(.729f,1.11f,sqrt(p.x*p.x+.94f*p.y*p.y));
    float late=ss(69.24f,71.534f,t);
    float3 fog=float3(.0501,.0509,.0513)-.0116f*late-.0121f*vignette;
    int2 id=int2(floor((sky+float2(512,256))/64.f));
    if(any(id<0)||any(id>=int2(17,9)))return fog;
    int bin=id.x+17*id.y;
    float energy=0.f;
    for(int i=starOffset[bin];i<starOffset[bin+1];++i){
        float3 star=catalogue[starIDs[i]];
        float2 delta=sky-star.xy;
        float r2=dot(delta,delta);
        float strength=.073f+.187f*star.z;
        float psf=exp(-r2*3.08f)+.023f*exp(-r2*.571f);
        energy+=strength*psf;
    }
    float response=1.37f-.402f*ss(67.71f,69.54f,t);
    return fog+float3(.811,.931,1.f)*energy*response;
}
// A single cloud field shadows both the ground and the passing beams.
inline float banks(Volume vol,float3 p) {
    float3 coord=p*26.37f+float3(.16f,13.37f,-5.1f);
    float3 warp=coord+.697f*turbulence(vol,coord*.794f);
    return fbm(vol,warp,5,.594f);
}
inline float3 storm(Volume vol,float3 n,float3 view,float t,float scale){
    float3 pos=n*18.f;
    float3 vortex=turbulence(vol,pos*.28f);
    float3 warp=pos+1.04f*vortex+.46f*turbulence(vol,pos+.74f*vortex);
    float3 u=warp*float3(1,2.7f,1.4f);
    u+=.21f*turbulence(vol,u*2.5f)+.07f*turbulence(vol,u*6.f);
    float cover=fbm(vol,u*.69f,7,.59f);
    float fine=fbm(vol,u*5.f,6,.62f);
    float filament=exp(-abs(cover-.03f)*9.f);
    float cloud=ss(-.14f,.4f,cover+fine*.16f);
    float curl=ss(-.27f,.51f,fbm(vol,warp*1.6f+.06f*fine,5));
    float amp=.055f+.58f*cloud+.37f*filament*(.38f+.72f*curl)+.61f*max(0.f,fine)*curl;
    float light=.068f+.101f*ss(62.91f,63.92f,t)-.083f*ss(64.f,65.4f,t);
    light+=.063f*ss(.25f,.8f,n.z)+.113f*g((n.z+.32f)*12.f)*ss(65.6f,65.f,t);
    float rim=pow(1.f-max(0.f,view.z),1.6f);
    float3 tint=mix(float3(.24f,.47f,.61f),float3(.58f,.79f,1.f),cloud);
    float3 sea=float3(.008f,.024f,.031f)+(float3(.012f,.049f,.078f)+.03f*rim)*ss(62.6f,64.3f,t);
    float fill=ss(.325f,.42f,n.z);
    float ring=ss(.915f,.869f,n.z)*fill;
    float pole=ss(.922f,.946f,n.z);
    float fog=ss(63.95f,64.75f,t);
    float detail=ss(-.22f,.77f,fine+filament*.31f);
    light+=.099f*ss(62.47f,64.f,t)*ss(65.f,63.f,t)*detail;
    float3 surface=sea+light*tint*amp;
    float dark=ss(59.84f,61.93f,t)*ss(64.53f,62.34f,t);
    surface+=float3(.001,.014,.016)*dark*(.53f+.62f*cloud+.18f*filament);
    float blueHour=ss(62.25f,63.03f,t)*ss(64.49f,63.1f,t);
    float ramp=ss(-.42f,-.21f,n.z);
    surface+=float3(.367,.686,.847)*blueHour*ramp*(.054f+.084f*amp+.18f*filament*abs(fine));
    float trail=n.y+.102f+.15f*n.z+.008f*fbm(vol,warp*.8f,5);
    float wisps=g(trail*105.f)*(.42f+.6f*detail)+.42f*g(trail*52.f)+.44f*g((trail-.018f)*210.f);
    float ridge=view.y+view.x*.362f-.011f+.011f*cover+.003f*fine;
    float bands=g((ridge+.035f)*79.f)+.79f*g((ridge+.056f)*216.f)+.5f*g((ridge+.036f)*46.f);
    surface+=float3(.38f,.65f,.821f)*bands*(.094f+.148f*detail)*ss(63.04f,63.67f,t)*ss(64.74f,64.08f,t);
    surface+=float3(.4,.63,.79)*wisps*.34f*ss(62.6f,63.9f,t)*ss(65.f,64.f,t);
    surface+=float3(.39f,.64f,.72f)*(.03f+.19f*detail)*g((n.z+.25f)*7.1f)*ss(62.8f,63.4f,t)*ss(65.4f,64.f,t);
    surface+=float3(.57f,.79f,.95f)*fog*(ring*.135f+pole*.049f)*(.64f+.55f*detail);
    surface+=float3(.4f,.64f,.78f)*ss(64.6f,65.5f,t)*ss(67.6f,66.f,t)*fill*ss(-.5f,.65f,view.x)*.14f;
    surface+=float3(.075,.121,.164)*rim*ss(64.f,66.f,t);
    surface+=float3(.07,.1,.12)*ss(.5f,.91f,n.z)*(.57f+.49f*cloud);
    float closePass=ss(61.91f,63.28f,t)*ss(65.28f,64.31f,t);
    if(closePass>.001f){
        float3 curlField=n*64.f;
        float3 swirl=.77f*turbulence(vol,warp*2.11f)+.36f*turbulence(vol,warp*4.22f);
        float3 front=curlField+swirl+.179f*turbulence(vol,curlField*2.68f+swirl);
        float lace=fbm(vol,front*float3(1.f,1.8f,1.22f),7,.631f);
        float threads=fbm(vol,front*float3(5.3,9.16,5.4)+2.31f*swirl,5,.57f);
        float fogRim=exp(-abs(.381f*lace+cover+.083f*threads-.11f)*21.f);
        float caustic=.316f*lace+.176f*threads+.273f*fogRim+.68f*lace*threads;
        float lit=closePass*(.33f+.714f*ramp)*(.23f+.91f*cloud+.51f*filament);
        surface*=1.f-.309f*closePass;
        surface+=float3(.429,.686,.838)*lit*(.027f+.371f*caustic);
        float rip=n.y+.102f+.15f*n.z+.012f*fbm(vol,warp*.94f,6)+.004f*lace;
        float ribbon=g(rip*122.f)+.41f*g((rip+.018f)*307.f);
        surface+=float3(.43,.69,.86)*ribbon*closePass*(.11f+.37f*lace+.14f*detail);
    }
    // Sheared cloud filaments rooted at the second engine bank. A common
    // great-circle tangent keeps the two wakes fixed to the rotating planet.
    if(closePass>.001f){
        float3 anchor=float3(-.972469f,.151268f,-.177263f);
        float3 ahead=float3(-.203f,-.217f,.956f);
        float3 across=normalize(cross(anchor,ahead));
        ahead=normalize(cross(across,anchor));
        float along=atan2(dot(n,ahead),dot(anchor,n));
        float offset=dot(n,across);
        float2 local=float2(along,offset);
        float3 drift=float3(local*float2(17,46),1.213f);
        float3 shear=turbulence(vol,drift*.856f);
        float scud=fbm(vol,drift+shear*.86f,6,.607f);
        float vapor=fbm(vol,drift*5.21f+shear*.79f+11.8f,5,.639f);
        float core=offset+.0046f*scud+.0031f*vapor-.0017f*sin(47.f*along);
        float fanning=.0071f+.0461f*along;
        float eddy=g((core-fanning)*143.f)+g((core+fanning)*172.f)+.083f*g(core*47.f);
        float cut=ss(-.061f,.08f,along)*ss(.407f,.293f,along);
        float brush=ss(-.026f,.31f,scud+.36f*detail+.56f*vapor);
        float jet=eddy*cut*(.49f+.386f*brush+.52f*scud+.681f*vapor);
        float broad=g((offset+.011f*cloud)*12.f)*ss(-.149f,.039f,along)*ss(.469f,.24f,along);
        float windGust=g((offset-.086f-.014f*scud)*139.f);
        surface*=1.f-closePass*(.188f+.198f*ss(.074f,-.16f,along));
        surface+=(float3(.288,.633,.892)*jet*.21f
                   +float3(.279,.718,.907)*broad*(.021f+.024f*brush+.031f*scud)
                   +float3(.425,.72,.877)*windGust*cut*(.037f+.091f*brush))*closePass;
        surface+=float3(.002,.014,.023)*closePass*(.36f+.64f*cloud);
    }
    float turnOver=ss(62.57f,63.24f,t)*ss(63.96f,63.45f,t);
    surface+=float3(.025,.061,.061)*turnOver*(.29f+amp+.41f*filament)*ss(-.57f,-.223f,n.z);
    float bankPass=ss(61.41f,62.51f,t)*ss(65.19f,64.17f,t);
    if(bankPass>.0001f)surface=mix(surface,nightside(vol,n,t),bankPass);
    // Small isolated settlements, warm against the cold limb.
    float3 city=float3(float2(atan2(n.x,-n.y),asin(clamp(n.z,-1.f,1.f)))*28.f,0);
    float2 block=floor(city.xy);
    float2 delta=(fract(city.xy)-.5f)*float2(1,1.3);
    float luck=hash(block);
    float dotcity=g(length(delta)*48.f)+.17f*g(length(delta)*12.f)+.035f*g(length(delta)*4.f);
    float streets=(g(delta.y*520.f)+g((delta.x-delta.y*.74f)*590.f))*g(length(delta)*8.f);
    float2 cityUV=rot(delta*63.f,.482f+luck*4.53f);
    float spike=(g(cityUV.x*2.061f)+g(cityUV.y*2.753f))*g(length(cityUV)/12.f);
    float districts=ss(.73f,.987f,hash(block+floor(delta*42.f)))*g(length(delta)*6.4f);
    surface+=float3(1,.62,.39)*ss(.907f,.987f,luck)*(.77f*dotcity+.088f*streets+.119f*spike+.115f*districts)*ss(65.24f,63.25f,t)*ss(63.57f,64.24f,t);
    // Narrow meridian and parallel service lines, interrupted between groups.
    float latitude=acos(clamp(n.z,-1.f,1.f));
    float meridians=atan2(n.y,n.x)*36.f/(2.f*PI)-.212f;
    float parallels=latitude/(PI*(28.f/(30.f*180.f)));
    float a=seam(meridians);
    float b=parallels<68.f?seam(parallels/6.f):abs(parallels-70.f)/6.f;
    float grid=.088f*g(a*41.f)+.071f*g(b*37.f);
    float glint=.15f+.81f*ss(.12f,.78f,vnoise(vol,n*97.f));
    float breakup=.415f+.784f*ss(.31f,.74f,vnoise(vol,n*42.f+3.82f*curl));
    float face=ss(64.2f,66.7f,t);
    float belt=ss(28.71f,30.f,parallels)*ss(70.6f,69.77f,parallels);
    surface*=1.f-.247f*ring*face;
    surface+=float3(.39f,.61f,.8f)*face*belt*grid*glint*.339f*breakup;
    surface+=float3(.5,.68,.8)*ss(63.2f,63.82f,t)*ss(64.5f,64.f,t)*g((view.y+.39f*view.x+.081f+.024f*detail)*56.f)*.051f*(.4f+.82f*detail);
    float delayed=ss(65.41f,66.4f,t)*ss(68.94f,67.27f,t);
    float mist=ss(.33f,.458f,n.z)*ss(.907f,.831f,n.z);
    surface+=float3(.391,.643,.9)*mist*(.108f+.147f*cloud+.23f*fine)*ss(65.4f,66.8f,t)*ss(-.6f,.66f,view.x);
    float sheen=ss(64.05f,64.36f,t)*ss(65.43f,65.01f,t)*ss(.433f,.537f,n.z);
    surface+=float3(.51f,.786f,.925f)*sheen*(.042f+.107f*amp);
    float darkClimb=ss(66.06f,66.81f,t)*ss(68.21f,67.45f,t);
    surface+=float3(.084,.13,.15)*darkClimb*ss(.15f,-.68f,view.x)*(.67f+.59f*detail);
    surface+=float3(.06,.096,.127)*delayed*ss(.9f,.946f,n.z);
    float finalGlow=ss(67.96f,69.58f,t)*ring;
    surface+=float3(.19,.333,.415)*finalGlow*(.242f*cloud+.18f*curl+.23f*fine-.152f);
    float opacity=ss(64.73f,66.67f,t)*ss(.91f,.827f,n.z)*ss(.14f,.431f,n.z);
    if(opacity>.0001f){
        float blanket=banks(vol,n);
        float hills=ss(-.31f,.48f,blanket);
        float edge=exp(-abs(blanket-.079f)*9.13f);
        float layer=ss(65.08f,65.651f,t)*ss(68.08f,67.09f,t)*ss(.419f,-.511f,view.x)*opacity*.45f;
        surface+=float3(.336,.652,.764)*layer*(.114f*hills+.197f*blanket+.102f*edge-.133f);
        float3 field=81.f*n+2.74f*turbulence(vol,n*22.f);
        float scatter=fbm(vol,field,4,.63f);
        float spray=fbm(vol,field*2.71f,4,.55f);
        float cells=ss(.18f,.8f,spray+.74f*scatter+.11f*cloud);
        float breath=ss(-.43f,.62f,view.x+.5f*view.y);
        surface+=float3(.37,.622,.833)*opacity*(-.021f+.012f*breath+.016f*cloud+.186f*cells+.129f*scatter+.107f*spray);
        float vapour=ss(66.63f,68.94f,t)*opacity;
        float puffs=.125f*spray+.104f*scatter+.22f*cells-.067f;
        surface+=float3(.48,.75,.902)*vapour*(breath*(.088f+puffs*.756f)+.024f*edge-.018f);
        float subpolar=ss(.893f,.854f,n.z)*ss(.771f,.877f,n.z);
        surface+=float3(.41,.716,.92)*vapour*subpolar*(.113f+.66f*spray);
    }
    float passHaze=ss(64.07f,64.39f,t)*ss(65.61f,64.87f,t);
    float coverHaze=ss(.351f,.519f,n.z)*passHaze;
    surface+=float3(.396,.67,.882)*coverHaze*(.039f+.041f*cloud+.092f*fine);
    return surface;
}
// Diffuse light from lines of engines seen through the limb. Rays share
// a projected vanishing point, so the fan foreshortens as the camera turns.
inline float3 scattering(float2 pix,constant Frame& f,Volume vol){
    float t=f.screen.z;
    float R=f.globe.z;
    float2 u=(pix-f.globe.xy)/R;
    float r=length(u);
    float a=atan2(u.y,u.x);
    float mixRight=ss(-.81f,.77f,u.x);
    float haze=ss(64.6f,66.4f,t)*ss(70.f,66.8f,t);
    float tilt=2.79f*ss(69.f,65.4f,t)+.32f;
    float2 vp=float2(-tilt,.31f);
    float2 delta=normalize(u-vp+float2(.00001f));
    float angle=atan2(delta.y,delta.x);
    float3 slices=float3(cos(angle),sin(angle),1.6f);
    float3 profile=random4(vol,slices*19.f).xyz;
    float3 fine=random4(vol,slices*65.f).xyz;
    float3 detail=random4(vol,slices*299.f).xyz;
    float shafts=pow(max(.01f,profile.x*.76f+profile.y*.42f),3.f)*1.38f;
    shafts+=.26f*pow(fine.y*1.5f,3.f)+.12f*detail.z;
    float fade=exp(-max(0.f,r-.97f)*(2.76f-1.94f*mixRight));
    float beam=shafts*fade*ss(.85f,1.07f,r);
    beam*=ss(64.98f,66.f,t)*(mix(.025f,.079f,haze)+mixRight*mix(.047f,.207f,haze));
    beam*=.093f+.907f*ss(-.23f,.67f,delta.x)*(.31f+.69f*g((delta.y+.38f)*2.8f));
    float3 streaks=float3(cos(a),sin(a),.37f);
    float corona=pow(vnoise(vol,streaks*57.f),2.f)+.56f*pow(vnoise(vol,streaks*104.f),3.f);
    corona*=exp(-max(r-.978f,0.f)*6.7f)*ss(.87f,1.02f,r)*ss(65.f,67.f,t);
    float finalCone=ss(66.84f,68.85f,t);
    float direction=ss(-.6f,.57f,u.x-.36f*u.y);
    beam*=.977f-finalCone*.371f;
    float lightWall=ss(65.34f,65.95f,t)*ss(67.18f,66.17f,t)*ss(.31f,.84f,u.x);
    beam+=lightWall*ss(.868f,1.061f,r)*exp(-1.46f*max(0.f,r-1.f))*(.10f+.061f*detail.x);
    // Faint, irregularly separated sunward plumes fan out behind the limb.
    float spread=ss(67.22f,69.41f,t);
    float gaps=.098f+1.143f*vnoise(vol,streaks*7.3f);
    float flicker=pow(vnoise(vol,streaks*59.f),3.4f)+.34f*pow(vnoise(vol,streaks*141.f),2.7f);
    float outer=gaps*(.41f+.69f*shafts+1.07f*flicker);
    beam+=spread*ss(.939f,1.051f,r)*exp(-3.81f*abs(r-1.f))*outer*(.013f+.030f*direction);
    beam+=spread*.015f*ss(.96f,1.19f,r)*g((r-1.f)*1.29f)*pow(profile.y*1.14f,3.16f)*ss(-.12f,.56f,u.x-.27f*u.y);
    float symmetry=ss(66.3f,68.32f,t);
    beam+=symmetry*.042f*shafts*ss(1.f,1.16f,r)*exp(-2.61f*abs(r-1.f))*(1.f-direction);
    float sunrise=ss(65.73f,66.26f,t)*ss(68.95f,67.57f,t);
    float source=ss(.392f,.93f,u.x)*ss(.962f,1.161f,r);
    float density=pow(fine.x,3.37f)*.293f+pow(profile.x,4.69f)*.418f+pow(detail.x,6.12f)*.47f;
    float grouping=(.217f+.793f*profile.z)*g((delta.y+.11f)*1.37f);
    beam+=.593f*source*sunrise*density*grouping*exp(-1.483f*max(0.f,r-.98f));
    return float3(.48f,.789f,.995f)*(beam+corona*(.184f-.122f*finalCone)*(.56f+.43f*direction));
}

inline float3 polarTurn(constant Frame& f){
    float t=f.screen.z;
    float transit=ss(63.69f,64.22f,t)*ss(65.22f,64.42f,t);
    float twist=ss(63.98f,64.25f,t)*ss(65.17f,64.69f,t);
    float tilt=-1.91f*g((t-64.447f)/.258f)+1.444f*g((t-64.782f)/.193f)+1.13f*g((t-64.24f)/.107f);
    float entry=.968f*g((t-64.347f)/.109f)+.227f*g((t-64.626f)/.092f)-.416f*g((t-64.867f)/.089f);
    float turn=.156f*ss(64.89f,65.25f,t)*ss(65.953f,65.584f,t);
    return f.axis.xyz+float3(-4.49f*transit+tilt+entry+turn,-14.61f*twist,-4.06f*transit)*(PI/180.f);
}
// The polar rows pass in front of a pair of dark openings in the clouds.
// Coordinates are tied to the rotating sphere and shared by lights and cloud.
inline float westernBanks(float theta,float phi){
    float cut=g((theta-61.f)/9.1f)*g((phi-1.43f)/2.64f);
    float upper=g((theta-55.69f)/10.2f)*g((phi+10.7f)/3.96f);
    float far=g((theta-44.78f)/5.09f)*g((phi-1.23f)/6.1f);
    float north=g((theta-60.f)/8.04f)*g((phi-15.08f)/5.19f);
    float a=g((phi+3.147f)/2.61f)*(g((theta-53.74f)/3.01f)+.537f*g((theta-60.f)/4.11f));
    float b=g((phi-5.461f)/2.22f)*g((theta-55.214f)/4.623f);
    float c=g((phi-9.52f)/2.9f)*(.523f*g((theta-61.f)/2.97f)+.536f*g((theta-49.07f)/2.972f));
    float arc=g((phi+8.471f)/6.27f)*g((theta-39.23f)/5.13f);
    return .273f*a+.267f*b+.192f*c+.124f*arc-.208f*cut-.143f*upper-.182f*far-.169f*north;
}
// Invert the perspective of the ring to find the longitude, height and
// self-occlusion of the jet crossing this pixel. The ring is 6 degrees
// beyond the equator of the model. Each source has four offset streams.
inline float3 rimExhaust(float2 pix,constant Frame& f,Volume vol){
    float4 c=f.model[26];
    float3 axis=f.model[27].xyz;
    float t=f.screen.z;
    float2 d=(pix-.5f-c.xy)*float2(-1,1)/c.z;
    float r=length(d);
    float e=atan2(d.y,d.x)-axis.y;
    if(abs(e)>1.48f || r<.706f || r>1.33f)return 0.f;
    float cs=cos(e),sn=sin(e);
    float p=cos(axis.x)*sn;
    float lon=atan2(p,cs)+asin(.105104235f*sin(axis.x)*sn*rsqrt(cs*cs+p*p));
    float index=((lon-axis.z)*57.29578f+.52f)/3.8f;
    float z=-.10452846f*cos(axis.x)+.99452189f*sin(axis.x)*cos(lon);
    float span=sqrt((c.w*c.w-1.f)*(1.f-z*z));
    float altitude=r*c.w/(r*z+span)-1.f;
    float side=z-1.f/c.w;
    float seen=ss(-.012f,.008f,side);
    float behind=mix(ss(.9982f,1.004f,r),1.f,seen);
    float3 fit=f.model[25].xyz;
    float4 fan=f.model[24];
    float ang=clamp(index*.1f,-1.46f,1.46f);
    float2 drift=fan.xy+fan.zw*(t-66.5f);
    float h=clamp(altitude-.055f,-.081f,.168f);
    float correction=fit.x+fit.y*ang+fit.z*ang*ang+h*(drift.x+ang*drift.y);
    index-=correction;
    float group=floor(index+.5f);
    float4 rnd=random4(vol,float3(group*3.315f,77.431f,13.83f));
    float4 bias=random4(vol,float3(group*7.13f,41.f,91.f));
    float late=ss(65.47f,67.14f,t);
    float early=ss(66.17f,65.01f,t);
    float offset=(.5f-bias.z)*.041f;
    float band=index-group-offset;
    float shift=.081f+.018f*rnd.y+.009f*bias.x-.061f*max(0.f,altitude);
    float near=altitude+.0043f*(rnd.y-.38f)-.007f*early-.0027f;
    float spin=(bias.y-.5f)*.099f;
    float transit=ss(65.11f,65.61f,t)*ss(67.45f,66.67f,t);
    float width=.0093f+.005f*rnd.z+.0057f*late;
    float dia=.039f+.032f*rnd.w;
    float3 axis3=float3(cos(lon),sin(lon),.891f);
    float3 cloud=float3(46.71f*axis3.xy,altitude*17.f);
    float eddy=fbm(vol,cloud+1.2f*turbulence(vol,cloud*.67f),5,.639f);
    float mist=fbm(vol,cloud*float3(6.7,6.7,3.68)+2.3f*eddy,4,.62f);
    float energy=0.f,scatter=0.f;
    for(int i=0;i<4;++i){
        float u=near+((i&1)?1.f:-1.f)*(.0026f+.005f*bias.z);
        float off=i<2?-shift:shift;
        float offset=((i&1)?1.f:-1.f)*(.031f+.012f*bias[i])*(.22f+.781f*ss(.34f,.8f,bias.x));
        float v=band-off-offset*(.37f+.841f*transit)+(spin+.235f*(rnd[i]-.5f))*u;
        float spread=1.f+.249f*ss(.017f,.104f,u);
        float line=g(v/(width*spread));
        float L=.029f+.116f*rnd[i]+.012f*early+.057f*bias[i];
        float plume=ss(-.008f,.002f,u)*ss(L,.013f,u);
        float damp=.4f+.79f*bias[i];
        float power=damp*(.907f-.267f*late+.165f*mist);
        energy+=power*line*(.994f*plume+.144f*g((u-.005f)/.0051f)*seen+.213f*g((u-.045f)/.024f));
        scatter+=g(v/(dia*spread))*(.097f*plume+.177f*g(u*56.f)+.041f*g((u-.024f)*19.f))*damp;
    }
    float comet=.69f+.611f*rnd.w;
    float beam=ss(-.018f,.001f,near)*ss(.193f+.076f*bias.x,.017f,near);
    float vapor=ss(-.17f,-.041f,near)*ss(.119f,.001f,near);
    float crest=g((near+.009f+.004f*eddy)*87.f)*(.123f+.667f*early);
    float foot=ss(-.041f,-.002f,near)*ss(.029f,.011f,near);
    float edge=1.f+.0026f*eddy+.0009f*mist;
    float rim=g((r-edge)*338.f)*(.133f+.166f*early)+g((r-edge+.006f)*74.f)*(.087f+.057f*early);
    rim*= (.764f+.61f*eddy+.609f*mist)*ss(67.8f,66.94f,t);
    float dust=vapor*(.041f+.097f*early)*(.619f+1.381f*eddy+1.114f*mist);
    float blur=g((band+.041f*mist)*5.91f)*(.8f+1.16f*eddy+.77f*mist);
    float wake=blur*(.076f*beam+.289f*foot+.065f*g((near-.024f)*47.f));
    float glancing=ss(65.04f,65.92f,t)*ss(67.69f,66.72f,t);
    float weight=(.69f+.43f*glancing)*(.451f+.589f*g(e*1.3f));
    float oblique=ss(1.451f,.962f,abs(e))*ss(1.319f,1.08f,r);
    float dusk=ss(67.03f,68.52f,t);
    float cloudy=(.377f+.623f*seen);
    float strength=(.33f+.73f*comet)*weight*(1.f-.51f*dusk);
    float major=g(group/.686f)+.66f*g((group-2.f)/.74f)+.41f*g((group+2.f)/.76f)+.42f*g((group-6.f)/.75f);
    float minor=g((group-1.f)/.76f)+g((group-7.f)/.76f)+g((group+9.f)/.83f)+.527f*g((group+5.f)/.83f);
    float intensity=(.857f+.39f*major-.69f*minor)*(.883f+.54f*late);
    float source=g((abs(band)-shift)*22.f);
    float spark=source*(.49f*g((near-.002f)*219.f)+.079f*g((near-.002f)*82.f));
    float sparkle=ss(-.002f,.009f,near)*ss(.078f,.005f,near);
    float echo=g((abs(band)-shift)*52.f)*sparkle*(.83f+.416f*bias.x);
    float3 core=float3(.476,.849,.969)*(energy+spark+.241f*echo)*behind*intensity;
    core*=1.217f+.841f*late-.637f*early;
    core*=1.f-.361f*ss(65.73f,66.31f,t)*ss(67.67f,67.26f,t)*g((r-1.019f)*36.f);
    core+=float3(.641,.832,1.f)*g((r-1.014f)*133.f)*source*behind*late*intensity*(.374f+.204f*late);
    float dot=g((band-.24f*(bias.w-.5f))*59.f)*g((r-1.007f-.043f*bias.y)*244.f);
    core+=float3(.579,.829,1.f)*dot*(.283f+1.637f*rnd.z)*ss(.43f,.81f,rnd.x);
    core+=float3(.371,.724,.923)*(.21f+.328f*late)*g((band+.028f*eddy)*15.f)*g((near-.017f)*31.f)*bias.z;
    float3 spill=float3(.264,.641,.914)*(scatter*.87f+wake)*(.67f+.33f*behind)*(.923f+.288f*late-.341f*early);
    float3 haze=float3(.304,.633,.886)*(rim+dust+cloudy*crest*(.33f+.349f*eddy+.23f*mist));
    float head=g((band+.006f)*6.713f)*g((near-.006f)*61.f);
    haze+=float3(.278,.582,.786)*head*(.161f+.174f*late)*(.647f+.565f*eddy)*(.74f+.27f*behind);
    float spindrift=ss(-.211f,-.013f,near)*ss(.017f,-.013f,near);
    haze+=float3(.207,.381,.492)*spindrift*(.049f+.118f*eddy+.107f*mist);
    float strand=(.9f+.567f*eddy+.313f*mist)*g((r-edge+.0046f)*499.f);
    haze+=float3(.583,.781,.914)*strand*(.138f+.171f*transit);
    core*=.903f+.512f*g((t-65.834f)/.341f)+.394f*ss(67.04f,67.71f,t);
    return (strength*(core+spill)+haze)*oblique;
}
inline float3 night(float2 pix,constant Frame& f,Volume vol,Volume polarStorm) {
    float t=f.screen.z;
    float4 gl=f.globe;
    float2 xy=(pix-gl.xy)/gl.z*float2(1,-1);
    float r=length(xy);
    float3 sky=t>=66.55f?distantSky(pix,f):stars(pix,t,vol);
    if(t>65.8f && t<66.55f)sky=mix(sky,distantSky(pix,f),ss(65.8f,66.55f,t));
    float3 color=sky;
    float width=max(.002f,.37f/gl.z);
    if(r<1.f+width){
        float dist=(gl.w-sqrt(max(0.f,1.f-r*r)))/(1.f+r*r/(gl.w*gl.w-1.f));
        float3 v=normalize(float3(xy*dist/sqrt(gl.w*gl.w-1.f),gl.w-dist));
        float3 n=polar(v,f.axis.xyz);
        float3 surface=storm(vol,n,v,t,gl.z);
        if(t>64.01f&&t<65.91f) {
            float3 q=polar(v,polarTurn(f));
            float front=g((q.z-.427f)*26.f);
            float loose=g((q.z-.467f)*8.75f);
            float launch=g((t-64.59f)/.284f)*ss(.396f,.444f,q.z);
            float fume=launch*(.106f+.044f*loose)+(.141f*front+.032f*loose)*ss(64.01f,64.37f,t)*ss(65.91f,65.02f,t);
            surface+=float3(.439,.706,.938)*fume*(1.f+.59f*banks(vol,q));
        }
        if(t>64.16f && t<69.87f){
            float3 q=polar(v,polarTurn(f));
            float theta=acos(clamp(q.z,-1.f,1.f))*57.29578f;
            float phi=atan2(q.y,-q.x)*57.29578f;
            float arctic=ss(64.16f,64.54f,t)*ss(69.87f,67.11f,t);
            float turn=ss(64.1f,64.89f,t)*ss(65.98f,65.04f,t);
            float aperture=g((theta-43.15f)/11.74f)*g((phi+.89f)/21.f);
            float dawn=ss(64.f,64.67f,t)*ss(65.49f,64.81f,t);
            float filling=g((theta-50.f)/9.8f)*g((phi+.3f)/18.f);
            float shade=g((theta-53.7f)/6.04f)*g((phi-13.47f)/7.19f);
            shade+=.908f*g((theta-59.8f)/4.74f)*g((phi-2.12f)/4.16f);
            shade+=.724f*g((theta-43.51f)/6.23f)*g((phi-31.6f)/11.2f);
            shade+=.557f*g((theta-55.71f)/7.83f)*g((phi-38.06f)/9.18f);
            float cap=g((theta-30.2f)/5.14f)*g((phi-27.f)/29.f);
            float gap=g((theta-40.2f)/9.1f)*g((phi+23.f)/17.f);
            float ice=ss(65.15f,66.41f,t)*arctic;
            float light=turn*.056f*aperture+dawn*.092f*filling+ice*(.146f*cap+.106f*gap);
            float slope=westernBanks(theta,-phi);
            float passage=ss(64.13f,64.47f,t)*ss(68.631f,66.915f,t);
            float gain=light-.096f*arctic*shade+.531f*passage*slope;
            float capLight=ss(64.23f,64.5f,t)*ss(65.43f,65.14f,t);
            float shelter=ss(66.1f,65.66f,t)*ss(64.92f,65.391f,t);
            gain+=.093f*capLight*g((phi-12.08f)*.292f)*g((theta-54.18f)*.136f);
            gain+=.068f*capLight*g((phi+3.611f)*.148f)*g((theta-38.77f)*.136f);
            gain-=.095f*shelter*g((theta-37.94f)*.093f)*g((phi-7.1f)*.044f);
            gain+=.031f*ss(64.61f,64.91f,t)*ss(65.73f,65.291f,t)*g((theta-58.37f)*.071f);
            float align=g((theta-64.99f)/1.57f)*ss(65.4f,64.7f,t)*passage;
            gain+=.042f*align;
            surface+=float3(.548,.738,.88)*gain*(.97f+.311f*banks(vol,q));
        }
        if(t>63.63f&&t<66.458f){
            float4 shift=f.model[33];
            float2 off=float2(f.model[34].x,shift.x)*float2(1,-1)/gl.z;
            float2 p=(xy-off)/(1.f+shift.y);
            float r2=dot(p,p);
            if(r2<1.f){
                float q=gl.w*gl.w-1.f;
                float z=q/(gl.w+sqrt(1.f-r2));
                float3 shell=float3(p*z/sqrt(q),gl.w-z);
                float3 body=polar(shell,f.axis.xyz+float3(shift.zw,0)*.01745329252f);
                float cloudCover=ss(.528f,.348f,body.z)*ss(-.267f,-.05f,body.z);
                cloudCover*=ss(63.63f,64.08f,t)*ss(66.458f,65.809f,t)*ss(1.f,.97f,r2);
                if(cloudCover>.001f)surface+=cloudCover*skirt(vol,body,t);
            }
        }
        if(t>64.24f && t<66.294f)surface=stormCrossing(surface,pix,f,vol,polarStorm);
        color=mix(surface,sky,ss(1.f-width,1.f+width,r));
    }
    float bright=(.034f+.174f*ss(64.3f,66.5f,t))*ss(69.f,65.f,t)*(.14f+.68f*ss(-.8f,.97f,xy.x));
    float shell=g((r-1.f)*47.f)+.61f*g((r-.992f)*17.f)+.19f*g((r-1.f)*6.f);
    color+=bright*float3(.48f,.78f,1.f)*shell;
    float last=ss(65.f,67.f,t);
    float direction=ss(-.69f,.78f,xy.x+.718f*xy.y);
    float shade=mix(1.f,mix(.373f,1.05f,direction),last);
    float pale=ss(1.f,.59f,r);
    color*=mix(shade,1.f,max(.76f*pale,ss(1.03f,1.48f,r)));
    float disc=g((r-.88f)*3.3f)*direction;
    color+=float3(.53f,.73f,.92f)*disc*(.148f*last+.055f*ss(65.f,66.3f,t)*ss(68.5f,66.6f,t));
    color+=float3(.023,.088,.109)*g((r-.928f)*3.71f)*ss(64.26f,64.91f,t)*ss(66.8f,65.6f,t)*ss(-.22f,-.75f,xy.x);
    // Refraction and diffraction close to the dark limb.
    float az=atan2(xy.y,-xy.x);
    float detail=ss(.23f,.552f,vnoise(vol,float3(az*104.f,11,6)));
    float jets=ss(64.55f,65.29f,t)*ss(68.59f,67.1f,t)*ss(.37f,-.73f,xy.x);
    float rayModel=ss(64.68f,65.051f,t);
    float3 bareLimb=color;
    if(jets>.0001f && rayModel<1.f){
        float4 arc=f.model[35];
        float2 q=(pix-arc.xy)/gl.z-float2(1,0);
        float elev=atan2(q.y,-q.x);
        float radial=length(q)-1.f;
        float near=ss(66.21f,65.04f,t);
        float scale=1.f+.108f*near*elev*elev;
        float angle=elev*180.f/PI*scale;
        float index=(angle-arc.z)/arc.w;
        index+=.064f*sin(index*2.088f)+.042f*sin(index*4.3f);
        float cell=floor(index+.5f);
        float4 p=random4(vol,float3(cell*3.315f,77.431f,13.83f));
        float bend=elev*(.314f+.141f*near)+.093f*near;
        float v=index-cell+(.5f-p.x)*.122f-bend*radial*10.f;
        float h=(.052f+.029f*p.w)*(.96f+.37f*near);
        float w=.0151f+.008f*p.y+.004f*ss(66.29f,67.37f,t);
        float u=radial-(p.y-.61f)*.013f+.0018f;
        float plume=ss(-.008f,.005f,u)*ss(.091f+.079f*p.w,.008f,u);
        float end=ss(-.013f,-.002f,u)*ss(.066f+.099f*p.z,.006f,u);
        float L=g((v-h)/w),R=g((v+h)/w);
        float pair=(.797f+.263f*p.w)*L*plume+(.531f+.457f*p.x)*R*end;
        float pairPhase=ss(65.21f,65.97f,t)*ss(67.57f,67.03f,t);
        float split=(.079f+.064f*p.z)*u*6.f;
        pair+=pairPhase*(.46f*g((v-split-h*.17f)/w)*end+.53f*g((v+split+h*.11f)/w)*plume);
        pair*=1.f+.527f*pairPhase*ss(.069f,.012f,u)*p.x;
        float core=g((abs(v)-h)/.046f)*g((u+.003f)*159.f);
        float spill=.116f*g(v*9.1f)*g((u+.005f)*32.f)+.042f*g(v*4.05f)*g((u-.001f)*13.7f);
        float energy=(.463f+1.12f*p.z+.407f*g(cell*.79f))*(.148f+.9f*g(elev*1.84f));
        energy*=1.f-.43f*ss(65.73f,65.06f,t);
        energy*=1.f-.289f*ss(67.02f,68.21f,t);
        float haze=(.057f+.093f*near)*g((u+.012f)*27.f)+(.061f+.087f*near)*g((u+.003f)*78.f);
        float shroud=ss(.02f,-.04f,radial)*ss(-.333f,-.105f,radial);
        float3 drift=float3(38.f*q,4.36f);
        float vapor=fbm(vol,drift+1.5f*turbulence(vol,drift*.53f),6,.592f);
        color+=float3(.414,.676,.87)*jets*(haze+.062f*shroud*(.83f+1.75f*vapor)+(.236f*core+spill)*energy);
        float wisps=.143f*g((abs(v)-h)*12.f)+.098f*g(v*6.33f)+.062f*g(v*4.7f);
        float motes=.161f*g((abs(v)-h)*18.f)*g((u-.042f-.027f*p.y)*49.f);
        float tail=ss(-.004f,.007f,u)*ss(.158f+.081f*p.x,.003f,u);
        float base=ss(65.83f,65.09f,t)*.063f*g((u+.012f)*19.f);
        base+=pairPhase*(.102f*g((radial+.005f)*91.f)+.017f*g((radial+.001f)*261.f))*(1.f+.91f*vapor);
        base+=.233f*pairPhase*g((u-.021f)*41.f)*g(v*5.04f)*p.x;
        base+=g((t-65.42f)/.62f)*.101f*g((u+.001f)*51.f);
        color+=float3(.326,.713,1.f)*jets*(energy*wisps*tail*(.59f+.73f*ss(65.34f,66.45f,t))+base);
        color+=float3(.63,.92,1.f)*jets*energy*(1.34f*pair+.359f*core+motes);
        color*=1.f-.49f*pairPhase*ss(.034f,.13f,u)*(.12f+.88f*p.w);
        color*=1.f-.188f*pairPhase*ss(.007f,.034f,u)*ss(1.f,.081f,abs(v))*(1.f-.48f*g((v-h)/w));
        color*=1.f-.13f*jets*g((radial+.041f)*11.f)*ss(.061f,.47f,abs(v));
    }
    if(jets>.0001f && rayModel>0.f)color=mix(color,bareLimb+jets*rimExhaust(pix,f,vol),rayModel);
    // At the pole, individual exhaust cones travel almost straight towards
    // the eye. The grazing ones break the silhouette into pale pencil beams.
    float phaseNear=ss(66.88f,68.55f,t);
    float spokes=pow(saturate(vnoise(vol,float3(cos(az),sin(az),.761f)*137.f)),5.f);
    float tip=pow(saturate(vnoise(vol,float3(cos(az),sin(az),.135f)*356.f)),3.f);
    float scattered=ss(.68f,.963f,r)*exp(-max(0.f,r-.97f)*(9.2f+5.1f*detail));
    color+=float3(.45,.697,.877)*phaseNear*scattered*(.024f+.453f*spokes+.149f*tip)*(.54f+.53f*direction);
    float3 rays=scattering(pix,f,vol);
    rays*=1.f-.66f*jets*ss(.841f,1.16f,r);
    float3 viewRay=float3(xy,.27f);
    float snow=fbm(vol,viewRay*18.f+turbulence(vol,viewRay*27.f),5,.62f);
    float coma=ss(66.57f,68.68f,t)*ss(.36f,.527f,r)*ss(1.08f,.883f,r);
    color+=float3(.518,.691,.821)*coma*(.102f+.158f*snow)*(.052f+1.28f*direction);
    color+=float3(.46,.661,.809)*g((t-69.42f)/.947f)*ss(1.152f,.85f,r)*(.058f+.027f*snow);
    color+=float3(.333,.613,.737)*g((r-.99f)*13.f)*(.105f+.238f*spokes)*phaseNear;
    color+=float3(.206,.459,.642)*jets*ss(.873f,.949f,r)*g((r-.955f)*15.f)
             *(.183f+.318f*detail)*ss(.521f,.83f,spokes+.782f*tip+.31f*snow);
    color*=1.f-.421f*ss(65.f,65.88f,t)*ss(69.f,68.f,t)*ss(-.63f,-1.03f,xy.x)*ss(1.32f,.91f,r);
    color*=1.f-.241f*g((t-63.44f)/.36f)*ss(561.f,111.f,pix.x);
    color-=float3(.052f,.069f,.086f)*ss(66.13f,67.13f,t)*ss(69.37f,68.21f,t)*g((r-.343f)*6.1f);
    rays*=1.f+.217f*g((t-66.31f)/.73f)*ss(.29f,.76f,xy.x);
    rays*=1.f-.42f*ss(66.72f,67.82f,t)*ss(.31f,-.71f,xy.x);
    float faceOn=ss(67.02f,69.16f,t);
    float ragged=pow(vnoise(vol,float3(cos(az),sin(az),3.11f)*69.f),2.4f);
    float skirting=ss(.70f,.96f,r)*ss(1.246f,1.018f,r)*faceOn;
    float spray=ss(.78f,1.05f,r)*ss(1.054f+.131f*ragged,.99f,r);
    color+=float3(.46f,.707f,.894f)*skirting*(.007f+.087f*spokes+.034f*ragged+.308f*spray*tip)*(.731f+.53f*direction);
    // Individual short jets break through the far edge. The falloff depends
    // on their bank and azimuth and not on the raster's horizontal axis.
    float3 bands=float3(cos(az),sin(az),.159f);
    float fringe=pow(vnoise(vol,bands*99.f),4.15f);
    float shards=pow(vnoise(vol,bands*193.f),3.1f);
    float exhaust=ss(.951f,.988f,r)*ss(1.15f+.169f*ragged,.969f,r);
    rays+=float3(.53,.773,.943)*(fringe*.766f+.281f*shards+.006f)*exhaust*faceOn*(.23f+1.82f*ragged);
    float north=ss(.14f,.76f,xy.y-.27f*xy.x);
    color+=float3(.37,.631,.798)*faceOn*ss(1.02f,.846f,r)*(.063f+.133f*north)*ss(.23f,-.63f,xy.x);
    float flare=ss(63.5f,63.89f,t)*ss(65.17f,64.44f,t);
    float receding=g((pix.y-22.f)*.016f)*g((pix.x-123.f)*.014f);
    color+=float3(.057,.083,.105)*flare*receding;
    float narrow=ss(63.91f,64.26f,t)*ss(64.82f,64.38f,t);
    color+=float3(.033,.063,.078)*narrow*ss(319.f,94.f,pix.x);
    color+=float3(.039,.072,.101)*narrow*ss(64.26f,64.46f,t)*ss(407.f,686.f,pix.x)*ss(919.f,684.f,pix.x);
    // Veiling light is strongest close to the first visible nozzle group.
    float litRim=ss(65.36f,66.01f,t)*ss(67.72f,67.28f,t);
    float dawnSide=ss(-.16f,.713f,xy.x);
    color*=1.f-.224f*litRim*dawnSide*g((r-.682f)*4.8f);
    color-=float3(.027,.054,.067)*g((t-65.697f)/.563f)*ss(-.39f,-.78f,xy.x)*g((r-.792f)*10.f);
    float sunward=g((t-66.78f)/.547f)*ss(.34f,.76f,xy.x);
    float thin=g((r-1.f)*37.f)*ss(65.32f,66.017f,t)*ss(67.24f,66.43f,t);
    color-=float3(.068,.098,.107)*thin*ss(.31f,.73f,xy.x);
    color+=float3(.034,.061,.071)*sunward*g((r-1.071f)*5.06f);
    float westSide=ss(64.1f,64.45f,t)*ss(65.8f,65.1f,t)*ss(218.f,97.f,pix.x);
    float toe=g((pix.y-339.f)/163.f)*g((pix.x-14.f)/106.f);
    color+=float3(.044,.091,.128)*westSide*toe;
    float fogCap=ss(64.37f,64.53f,t)*ss(65.33f,64.94f,t)*g((pix.x-92.f)/58.71f);
    color+=float3(.119,.177,.224)*fogCap*g((pix.y-28.f)/66.f);
    float occulted=ss(64.36f,64.804f,t)*ss(66.16f,65.611f,t)*ss(-.21f,-.68f,xy.x)*ss(1.002f,.944f,r);
    rays*=1.f-.978f*occulted;
    color=mix(color,bareLimb,.979f*occulted);
    float3 outSky=color+rays*(1.f+.47f*ss(66.1f,67.3f,t));
    if(t>66.23f){
        // The illuminated pole faces the eye. The family of exhaust cones
        // disperses into an uneven fan above the right-hand limb.
        float2 screen=float2(xy.x,xy.y)/max(.001f,r);
        float east=ss(-.066f,.71f,screen.x+.11f*screen.y);
        float dusk=ss(66.23f,68.09f,t);
        float late=ss(67.81f,69.24f,t);
        float northWest=g((screen.x+.685f)*2.59f)*ss(.09f,.51f,screen.y);
        float cloudBank=g((r-.834f)*6.91f);
        float northwest=dusk*northWest;
        outSky*=1.f-northwest*(.392f*cloudBank+.351f*g((r-.997f)*8.5f));
        outSky*=1.f-dusk*.092f*cloudBank*east;
        float shadow=ss(.237f,.79f,screen.y)*ss(.07f,-.28f,screen.x);
        float horizon=ss(.962f,1.19f,r)*ss(2.367f,1.12f,r);
        outSky*=1.f-dusk*horizon*(.21f+.159f*shadow);
        float3 branch=float3(screen,.525f);
        float plume=pow(vnoise(vol,branch*17.51f),2.f);
        float twig=pow(vnoise(vol,branch*45.71f),2.33f);
        float blast=pow(vnoise(vol,branch*219.7f),3.f);
        float ripple=fbm(vol,float3(xy*22.f,.713f),5,.618f);
        float bank=ss(.792f,.924f,r)*ss(1.11f+.07f*plume,.991f,r);
        float grain=(.037f+.159f*plume+.206f*twig+.452f*blast+.211f*ripple);
        float spires=grain*bank*(.161f+.494f*late)*(.24f+.641f*east+.284f*ss(.631f,.94f,screen.y));
        float fan=g((screen.y-.276f)*5.417f)*ss(.061f,.617f,screen.x);
        float corona=ss(.957f,1.066f,r)*exp(-1.538f*max(0.f,r-1.054f));
        float streaks=late*fan*corona*(.027f+.106f*plume+.073f*twig);
        float spatter=ss(.992f,1.047f,r)*ss(1.19f+.226f*plume,1.024f,r);
        float raysFront=(.339f+1.157f*east)*(.203f*blast+.29f*twig+.098f*plume-.144f);
        float white=pow(vnoise(vol,branch*153.71f),5.38f);
        spires+=late*spatter*(raysFront+.79f*white);
        float accent=ss(.27f,.86f,screen.x+.567f*screen.y);
        float arcing=g((screen.y-.198f)*9.24f)*ss(.21f,.61f,screen.x);
        float flares=g((screen.y+.256f)*13.236f)*ss(.117f,.61f,screen.x);
        float fineArc=pow(vnoise(vol,branch*81.19f),4.31f);
        float falloff=ss(.968f,1.061f,r)*ss(1.592f+plume*.913f+.256f*accent,1.021f,r);
        float raysEdge=ss(.967f,1.015f,r)*ss(1.061f+.189f*twig,1.f,r);
        float tower=pow(vnoise(vol,branch*121.f+float3(.074f,0,0)),4.71f);
        float diffuse=(.69f+accent)*(.454f*fineArc+.809f*tower-.111f);
        float rimBeam=(.1f+.41f*twig+.413f*plume)*(arcing+.78f*flares);
        float veil=.54f*late+.46f*dusk;
        streaks+=veil*(diffuse*raysEdge+.413f*rimBeam*falloff);
        outSky*=1.f-veil*ss(.932f,1.07f,r)*(.19f-.114f*accent-.12f*twig);
        float galaxy=g((r-1.183f)*2.41f)*ss(.611f,1.04f,r);
        streaks+=late*galaxy*(.051f*plume+.031f*twig+.053f*ripple-.019f);
        float frost=ss(.76f,.98f,r)*ss(1.417f,1.088f,r);
        outSky+=float3(.389,.666,.905)*(spires*.848f+streaks+frost*(.069f*plume+.047f*twig)*dusk);
        outSky*=1.f-veil*.311f*ss(.971f,1.024f,r)*ss(1.591f,1.077f,r)*(.97f-.63f*east);
        float exposed=ss(.72f,.973f,r)*ss(1.161f+.06f*plume,.978f,r);
        float cold=ss(.91f,.513f,screen.x);
        float plumeEnd=ss(.966f,1.034f,r)*ss(1.229f+.166f*plume,1.027f,r);
        float shard=pow(vnoise(vol,branch*149.14f),5.04f);
        float edgeGleam=plumeEnd*(-.036f+.021f*plume+.161f*twig+.678f*shard);
        float blade=pow(vnoise(vol,branch*297.67f+float3(0,.31f,2.17f)),5.867f);
        float champagne=ss(.917f,1.022f,r)*ss(1.072f+.124f*twig+.061f*tower,.988f,r);
        outSky+=float3(.471,.72,.946)*late*champagne*(2.34f*blade+.414f*white+.211f*plume);
        outSky*=1.f-.194f*late*ss(.998f,1.091f,r)*ss(1.6f,1.16f,r);
        outSky+=float3(.347,.604,.739)*veil*edgeGleam*(.561f+.173f*cold);
        outSky+=float3(.006,.014,.019)*late*exposed*(1.f+.579f*plume);
        outSky+=float3(.016,.029,.037)*late*cold*g((r-1.199f)*4.91f);
        float southern=ss(-.031f,-.61f,screen.y)*ss(.133f,-.361f,screen.x);
        outSky+=float3(.015,.027,.031)*southern*dusk*g((r-.818f)*6.27f);
        outSky*=1.f-.209f*dusk*ss(.02f,.501f,screen.y)*ss(.36f,-.02f,screen.x)*g((r-1.132f)*6.2f);
        float highlight=ss(.34f,.84f,xy.y-.49f*xy.x)*g((r-.925f)*7.f);
        outSky+=float3(.044,.087,.103)*highlight*g((t-67.16f)/.511f);
    }
    if(t>65.81f&&t<69.89f)outSky=fanOut(outSky,sky,xy*float2(1,-1),f,vol);
    return outSky;
}
// Warm clusters pass under the camera before the much larger engines
// come over the horizon. Each cluster contains several rings of tiny lights.
inline float3 nightPorts(float2 pix,float t,Volume vol){
    if(t<60.17f||t>64.25f)return float3(0);
    float3 total=0;
    for(int i=0;i<portCount;++i){
        Passage group=settlements[i];
        float dt=t*24.f-group.time.x;
        if(dt<group.time.z-2.9f||dt>group.time.w+3.7f)continue;
        float depth=1.f+dt*group.time.y;
        float2 center=group.pos.xy+dt*(group.pos.zw+dt*group.bend)/depth;
        float2 d=pix-center;
        if(dot(d,d)>18649.f)continue;
        float gate=ss(group.time.z-2.9f,group.time.z-.27f,dt)*ss(group.time.w+3.7f,group.time.w-.16f,dt);
        float scale=group.flux.y/pow(depth,1.221f);
        float angle=.82f-.0121f*dt;
        float2 local=rot(d,-angle);
        float2 q=local*float2(.89f,1.16f)/scale;
        float r=length(q);
        if(r>131.f)continue;
        float seed=float(i)*7.1745f;
        float3 p=float3(q*.136f,41.98f+seed);
        float tuft=fbm(vol,p,4,.573f);
        float glow=g(r/18.3f)*.063f+g(r/7.3f)*.096f;
        float town=glow*clamp(1.03f+1.73f*tuft,.2f,2.05f);
        float lanes=0;
        for(int j=0;j<23;j++){
            float id=seed+float(j);
            float radius=sqrt(float(j))*2.61f;
            float2 node=rot(float2(radius*(.76f+hash1(id+47.f)*.411f),0),id*2.392f);
            float2 delta=q-node;
            float spread=.79f+.813f*hash1(id+11.f);
            float block=g(length(delta)/spread);
            lanes+=block*(.23f+.39f*hash1(id+5.24f));
        }
        float2 tile=floor((q-9.3f)/29.f);
        float2 offset=fract((q-9.3f)/29.f)-.5f;
        float2 lightPos=.71f*(float2(hash(tile+seed),hash(tile+41.5f+seed))-.5f);
        float alone=ss(.449f,.966f,hash(tile+seed+2.69f))*ss(18.f,39.f,r);
        lanes+=g(length(offset-lightPos)*31.f)*alone*g(r/78.f)*.736f;
        town+=.93f*lanes;
        float light=group.flux.x*exp(-group.flux.w*max(0.f,dt));
        float stars=g(length(local)/(1.27f*scale+.69f))+.138f*g(length(local)/(3.71f*scale+.72f));
        float2 uv=rot(d,.226f+.36f*hash1(seed));
        stars+=.187f*g(length(uv)/(10.f*scale+4.f))*(g(uv.x/.53f)+g(uv.y/.51f));
        float core=group.flux.z*exp(-.013f*max(dt,0.f));
        if(i<3){
            light*=1.08f+(i==1?.49f:.17f)*g(dt/2.671f);
            if(i==1)light*=1.f-.259f*ss(9.f,17.f,dt);
        }
        if(i==5||i==6){core*=.771f-.208f*ss(7.f,25.f,dt);light*=1.17f;}
        if(i==5)core*=.843f;
        if(i==6)light*=.912f;
        float3 lamps=float3(.927,.676,.478)*town*light+float3(1,.796,.581)*stars*core;
        total+=lamps*gate;
    }
    return total;
}
kernel void orbit(Target dst [[texture(0)]],Volume vol [[texture(1)]], Volume stratusVol [[texture(2)]], Volume frontVol [[texture(3)]],Volume nightVol [[texture(4)]],Volume polarStorm [[texture(5)]],constant Frame& f [[buffer(0)]],uint2 id [[thread_position_in_grid]]){
    float2 pix=pixel(id,f);
    float t=f.screen.z;
    float3 color=t>=60.6f?night(pix,f,vol,polarStorm):float3(0);
    if(t<62.1f)color=mix(daylight(pix,f,vol,stars(pix,t,vol),stratusVol,frontVol),color,ss(60.6f,62.1f,t));
    if(t>59.863f&&t<63.222f)color=blueCrossing(color,pix,f,vol,nightVol);
    color+=nightPorts(pix,t,vol);
    dst.write(float4(color,1),id);
}

struct Emitter { float4 p,spec; uint kind,observed; };
struct Beam {float4 pos [[position]];float2 local; float4 shape [[flat]];float4 attr [[flat]];float3 power [[flat]];float4 station;};
vertex Beam beamVert(constant Frame& f [[buffer(0)]],device const Emitter* sources [[buffer(1)]],Volume vol [[texture(0)]],uint i [[instance_id]],uint v [[vertex_id]]){
    Emitter light=sources[i];
    float4 gl=f.globe;
    float t=f.screen.z;
    float3 turn=f.axis.xyz;
    if(light.spec.z<2.5f){
        // The leading arc of the polar array comes into sight before
        // the last lateral engine group turns away.
        turn=polarTurn(f);
        if(t>64.f&&t<68.89f){
            float sweep=ss(64.f,64.253f,t)*ss(68.83f,68.12f,t);
            gl=mix(gl,f.model[26],sweep);
            turn=mix(turn,f.model[27].xyz,sweep);
        }
    }
    float3 n=toView(light.p.xyz,turn);
    float3 pole=toView(float3(0,0,1),turn);
    float2 p=project(n,gl)-f.jitter.xy*f.jitter.zw;
    float lat=light.spec.z;
    if(lat<2.5f)p+=.5f*ss(64.15f,64.45f,t);
    bool side=lat>2.5f;
    float3 direction=side?normalize(n*.95f+pole*.045f):normalize(.91f*pole+.09f*n);
    bool close=lat>5.5f;
    if(close){
        float weight=lat<6.5f?.42f:lat<7.5f?.22f:lat<8.5f?.39f:.19f;
        direction=normalize(n+weight*pole);
    }
    float thrust=(side?.207f:.46f)*light.spec.y;
    float2 d=project(n+direction*thrust,gl)-p-f.jitter.xy*f.jitter.zw;
    float2 proj=(p-gl.xy)/gl.z;
    if(lat>1.5f&&!side){
        float screenWind=ss(64.03f,64.39f,t)*ss(66.89f,65.51f,t);
        float3 flow=light.p.xyz*24.11f;
        float2 offset=turbulence(vol,flow).xz+float2(light.spec.w,light.p.w)-.5f;
        float gust=ss(65.04f,65.64f,t)*ss(67.52f,66.21f,t);
        float drift=light.observed==2?.21f:1.f;
        p+=screenWind*gl.z*.00063f*offset*drift;
        p+=drift*gust*gl.z*.0011f*(float2(light.p.w,light.spec.w)-.5f);
        float zenith=ss(66.97f,68.73f,t);
        float2 shimmer=float2(light.p.w,light.spec.w)-.5f;
        float haze=ss(-.28f,.76f,proj.x-.58f*proj.y);
        p+=drift*gl.z*zenith*(.001f+.0026f*haze)*(.48f*offset+1.03f*shimmer);
    }
    float facing=ss(65.2f,67.f,t);
    if(!side){
        // Project the bank through the measured vanishing point. Engines
        // farther out have slightly different inclinations within each bank.
        float4 focus=f.model[36];
        float2 delta=proj*float2(1.f,focus.z)+focus.xy;
        float outside=ss(1.f,1.8f,lat);
        float spread=.014f+.233f*outside*ss(.24f,-.53f,proj.x)+.201f*ss(66.73f,68.71f,t)*outside;
        float deflect=spread*(light.p.w-.52f)+.012f*(light.spec.w-.5f);
        float travel=focus.w*(1.f+.239f*ss(.08f,.591f,proj.x));
        d=gl.z*rot(delta,deflect)*travel*light.spec.y;
        d*=1.f+outside*(.578f*light.spec.w-.41f);
        d*=1.f-.687f*outside*ss(65.28f,66.57f,t)*ss(68.38f,67.61f,t);
        d*=1.f-outside*ss(64.01f,64.49f,t)*ss(65.51f,64.91f,t)*(.739f-.359f*light.p.w-.31f*ss(64.29f,64.75f,t));
        float downwind=outside*ss(65.33f,66.44f,t)*ss(68.03f,67.29f,t)*ss(.37f,-.45f,proj.x);
        float2 plume=float2(.046f,.011f*(light.p.w-.5f))*gl.z*light.spec.y;
        d=mix(d,plume,.514f*downwind*(.19f+.81f*light.spec.w));
        float scissor=ss(65.13f,65.71f,t)*ss(67.32f,66.59f,t)*outside;
        d.y+=gl.z*.021f*scissor*ss(.17f,-.51f,proj.x)*(light.spec.w-.4f);
        // The turn is oblique. Both screen axes influence convergence.
        if(t>64.f && t<68.88f){
            float4 cone=f.model[28];
            float shear=.045f*ss(66.71f,65.09f,t)*ss(64.18f,64.66f,t);
            float2 localRay=float2(proj.x+cone.x+cone.y*proj.y,cone.z+cone.w*proj.y+shear*proj.x);
            float taper=ss(64.021f,64.295f,t)*ss(68.831f,68.13f,t);
            float2 axis=normalize(localRay+float2(1.e-7f,0.f));
            float dispersion=mix(.013f,.093f,ss(65.63f,66.76f,t))*outside;
            float2 tuned=rot(axis,dispersion*(light.p.w-.5f));
            d=mix(d,length(d)*tuned,taper*(1.f-.163f*ss(66.f,67.43f,t)));
            // The projected distance between the base and the end of a column
            // goes to zero as that base crosses the axis of convergence.
            float foreshortening=ss(65.41f,66.28f,t)*ss(68.32f,67.65f,t)*outside;
            float flight=ss(.008f,.923f,length(localRay));
            d*=mix(1.f,.039f+1.129f*flight,foreshortening);
            d.x+=foreshortening*ss(.92f,.15f,flight)*2.6f;
        }
    }else if(lat<3.5f) {
        d=mix(d,float2(.85f,proj.y*.9f+.12f)*length(d),.94f*ss(63.82f,63.23f,t));
    }
    if(close){
        // As the camera looks straight into a group, the projected plumes
        // shrink to the nozzles before reappearing on the far side of the axis.
        // Angular fits to 316 plume directions. Residual parallax in the
        // approaching bank is larger than in the six distant ones.
        const float2 vanishing[7]={float2(170.60,141.92),float2(187.79,165.69),float2(209.42,178.39),
            float2(228.86,192.90),float2(246.97,198.61),float2(267.16,207.01),float2(288.15,213.77)};
        const float4 trim[7]={float4(13.64,-2.24,20.88,-3.53),float4(-.6,2.29,-.95,3.24),
            float4(-.69,-5.42,10.8,3.54),float4(-5.64,-2.81,2.07,.14),float4(1.22,3.29,1.6,1.1),
            float4(-10.88,3.76,-3.8,2.73),float4(-9.46,-8.,-3.62,-3.18)};
        float step=clamp((t-63.125f)*4.363636f,0.f,6.f);
        int k=min(5,int(step));
        float4 drift=trim[int(lat)-6];
        float2 vp=mix(vanishing[k],vanishing[k+1],step-float(k))+drift.xy+drift.zw*(t-63.738f)*1.69f;
        float2 delta=p-vp;
        float foreshortening=mix(3.13f,.796f,ss(63.37f,64.61f,t));
        float2 flight=delta*foreshortening*light.spec.y;
        d=mix(flight,d,ss(64.62f,65.46f,t));
    }
    // At a glancing angle the central plumes pass over several rows of stations.
    if(lat<1.5f){
        float lean=ss(64.93f,65.59f,t)*ss(68.64f,67.54f,t);
        float rise=ss(66.13f,65.3f,t);
        float parallax=lat<.5f?-1.f:.821f;
        p+=float2(parallax,.031f)*lean*(.327f+rise*1.96f)*ss(67.08f,66.016f,t);
        p.y+=.314f*ss(66.47f,67.06f,t)*ss(67.89f,67.32f,t);
        float tip=ss(65.48f,66.079f,t)*ss(67.84f,67.17f,t);
        d*=1.f+lean*(.27f+.29f*light.p.w)-tip*(.433f-.216f*light.spec.w);
        d*=1.f-.318f*ss(66.59f,67.76f,t)*ss(69.306f,68.51f,t);
    }
    if(!side && t>67.84f){
        float late=ss(67.84f,69.53f,t);
        if(lat>1.5f){
            float longitude=atan2(light.p.y,light.p.x)*36.f/(2.f*PI);
            float major=ss(.16f,.017f,seam(longitude-.212f));
            float k=light.kind==2?(.853f-.109f*major):light.kind==3?1.49f:.733f;
            light.spec.x*=mix(1.f,k,late);
        }
        d*=1.f-(lat>1.5f?.829f:.267f)*late;
    }
    float L=clamp(length(d),.25f,1600.f);
    float size=gl.z*sqrt(gl.w*gl.w-1.f)/(gl.w-n.z);
    float r=clamp(size*(side?.00083f:.000983f),.334f,9.f);
    if(close)r*=1.06f+.09f*ss(63.6f,64.38f,t);
    if(lat<1.5f)r=max(r,mix(.337f,.422f,ss(66.97f,68.26f,t)));
    float visibility=ss(-.032f,.027f,n.z-1.f/gl.w);
    float fade=side?(close?ss(62.7f,62.97f,t):ss(63.6f,64.25f,t)):ss(64.03f,64.34f,t);
    float strength=visibility*fade*light.spec.x;
    if(close){
        strength*=.961f+.296f*ss(63.38f,63.1f,t)+.127f*g((t-64.03f)*3.3f);
        strength*=1.f-.23f*g((t-63.46f)*5.18f)*ss(482.f,112.f,p.x);
        if(lat>=7.5f && lat<8.5f)strength*=1.064f;
        strength*=1.f-.144f*g((t-63.45f)*3.23f);
        strength*=1.f-.394f*ss(63.54f,63.98f,t)+.184f*ss(64.37f,64.66f,t);
        strength*=1.f-.036f*ss(62.89f,63.13f,t)*ss(63.69f,63.31f,t);
        strength*=1.f+.219f*g((t-64.24f)/.278f);
        if(lat<6.5f)strength*=1.f-.21f*g((t-63.5f)/.17f);
        if(lat>=7.5f && lat<8.5f)strength*=1.f-.137f*g((t-63.59f)/.146f);
        if(lat>=9.5f)strength*=.798f;
        if(lat<6.5f)strength*=1.f-.274f*g((t-63.193f)/.193f);
        strength*=1.f-.091f*g((t-63.312f)/.177f);
        strength*=1.f-.091f*g((t-63.742f)/.244f);
        if(lat>=7.5f &&lat<8.5f)strength*=1.f-.119f*g((t-63.679f)/.317f);
        if(lat>=6.5f &&lat<7.5f)strength*=1.f-.113f*g((t-63.284f)/.23f);
        strength*=1.f-.206f*g((t-64.197f)/.29f)*ss(71.f,136.f,p.x);
        // Occlusion by clouds changes as each group passes the camera.
        float handoff=ss(63.81f,64.23f,t)*ss(65.136f,64.56f,t);
        if(lat<6.5f)strength*=1.f+.087f*g((t-63.574f)/.16f)-.15f*handoff;
        else if(lat<7.5f)strength*=1.f+.117f*g((t-63.711f)/.177f)-.055f*handoff;
        else if(lat<8.5f)strength*=1.f+.107f*g((t-63.711f)/.264f)-.091f*handoff-.064f*g((t-63.38f)/.091f);
        else if(lat<9.5f)strength*=1.f-.135f*handoff;
        else if(lat<10.5f)strength*=1.f+.348f*g((t-63.651f)/.19f);
        else if(lat<11.5f)strength*=1.f+.25f*g((t-63.967f)/.245f);
        else strength*=1.f+.078f*g((t-64.09f)/.14f);
    }
    else if(side && lat>4.5f)strength*=.52f*ss(64.21f,65.14f,t);
    else if(side && lat>3.5f)strength*=.81f;
    if(!side)strength*=mix(.972f,.581f,ss(65.4f,67.7f,t));
    if(side)strength*=mix(.899f,.043f,ss(64.62f,65.53f,t))*(1.f+.136f*g((t-64.5f)*3.f));
    if(side)strength*=1.f-.226f*ss(64.36f,64.681f,t)*ss(65.41f,64.996f,t)*ss(.952f,.818f,length(proj));
    if(side)strength*=1.f-.28f*ss(65.11f,65.67f,t)*ss(67.83f,66.98f,t);
    if(!side){
        float outer=ss(.53f,.94f,length(proj));
        float balance=ss(-.65f,.73f,proj.x-.85f*proj.y);
        strength*=mix(1.f,mix(.37f,.86f,balance),outer*facing);
        strength*=mix(1.f,1.f-.48f*ss(.73f,1.f,length(proj)),facing);
        if(lat<1.5f)strength*=1.36f+.221f*facing;
        if(lat<.5f)strength*=mix(1.22f,.61f,ss(67.46f,69.11f,t));
        else strength*=1.f-.15f*ss(64.6f,65.8f,t)*ss(67.4f,66.f,t);
        if(lat>1.5f){
            float aperture=ss(.06f,.91f,light.p.w);
            strength*=1.f+facing*(light.spec.w-.45f)*1.17f;
            strength*=mix(1.f,.54f+1.f*aperture,ss(65.13f,66.57f,t));
        }
        strength*=1.f+.32f*ss(65.32f,66.34f,t)*ss(68.17f,67.f,t);
        strength*=1.f-.38f*ss(-.522f,.66f,proj.x)*ss(65.51f,66.28f,t)*ss(68.71f,67.17f,t);
        strength*=1.f+.29f*ss(-.26f,-.86f,proj.x)*ss(65.38f,66.07f,t);
        strength*=1.f+.24f*ss(64.12f,64.42f,t)*ss(65.12f,64.53f,t);
        strength*=1.f-.19f*ss(68.23f,69.46f,t);
        if(lat>.5f && lat<1.5f)strength*=1.f-.363f*ss(67.58f,68.93f,t);
        if(lat>1.5f)strength*=1.f-.21f*ss(66.83f,68.f,t)*ss(.17f,-.57f,proj.x);
        strength*=1.f-.123f*ss(65.89f,66.41f,t)*ss(67.71f,66.97f,t)*ss(-.31f,.84f,proj.x);
        strength*=1.f-.079f*g((t-65.f)/.32f);
        float cross=ss(65.f,65.6f,t)*ss(68.2f,67.06f,t);
        if(lat>1.5f){
            float longi=atan2(light.p.y,light.p.x)*36.f/(2.f*PI);
            float latitude=(acos(light.p.z)/PI*180.f-27.3f)/3.43f;
            float split=seam(longi+.213f*latitude);
            float mass=.46f+.827f*ss(.471f,.091f,split);
            strength*=mix(1.f,mass,.864f*cross);
            strength*=1.f-.237f*cross*ss(.371f,.967f,proj.x);
            float border=ss(.766f,.38f,light.p.z);
            strength*=1.f-.175f*ss(65.54f,66.1f,t)*ss(67.97f,67.32f,t);
            float density=ss(65.38f,66.91f,t)*ss(69.31f,67.61f,t);
            float far=ss(67.26f,69.11f,t);
            strength*=1.f+border*(.382f+.987f*density+1.359f*far);
            strength*=1.f-(.303f*far+.164f*density)*ss(.55f,.904f,light.p.z);
            strength*=.964f+.291f*light.spec.w;
            strength*=1.f+.341f*far*ss(.129f,-.612f,proj.x)*ss(.807f,.438f,light.p.z);
            float highlight=ss(65.24f,65.9f,t)*ss(68.f,67.23f,t);
            strength*=1.f+highlight*.214f*ss(.373f,-.313f,proj.x)*ss(.98f,.68f,light.p.z);
            strength*=1.f-.139f*ss(65.31f,64.81f,t)*ss(64.19f,64.6f,t)*ss(.42f,.697f,light.p.z);
            float cloud=banks(vol,light.p.xyz);
            float oblique=ss(64.11f,64.45f,t)*ss(65.16f,64.88f,t);
            float firstArc=ss(.713f,.487f,light.p.z);
            strength*=1.f+oblique*(.409f-.433f*firstArc);
            float night=ss(64.21f,64.81f,t)*ss(68.57f,67.32f,t)*ss(.674f,.54f,light.p.z);
            float dim=g((light.p.y-.054f)*15.3f)+.864f*g((light.p.y-.246f)*18.f);
            strength*=1.f-.426f*dim*night*ss(-.41f,-.71f,light.p.x);
            float state=ss(-.181f,.303f,cloud+.18f*(light.spec.w-.5f));
            float theta=acos(light.p.z)*57.29578f;
            float phi=-atan2(light.p.y,-light.p.x)*57.29578f;
            float onset=ss(64.07f,64.43f,t)*ss(68.77f,67.19f,t);
            float shift=westernBanks(theta,phi);
            float blocked=ss(64.24f,64.47f,t)*ss(65.53f,65.03f,t);
            strength*=1.f+1.151f*shift*onset;
            strength*=1.f+.23f*onset*g((theta-65.29f)/.781f)-.084f*onset*g((theta-50.39f)/.71f);
            float meridian=ss(.26f,0.f,seam((phi-2.12f)/10.f));
            strength*=1.f-.23f*blocked*meridian;
            float ice=ss(64.02f,64.45f,t)*ss(68.967f,67.29f,t);
            strength*=mix(1.f,.798f+.419f*state,ice);
            float high=ss(66.4f,68.27f,t);
            float occlusion=ss(-.346f,.295f,cloud+.317f*(light.p.w-.5f));
            // Change the balance between grid lights, embedded clusters and
            // scattered infill as the angular spacing falls below pixel scale.
            float inspect=ss(64.22f,64.59f,t)*ss(69.134f,68.256f,t);
            float separation=ss(65.16f,66.85f,t);
            float seen=.5f*float(light.observed);
            float group=light.kind==2?mix(.603f,.784f,separation)*mix(.552f,1.068f,seen):
                        light.kind==3?mix(.831f,1.493f,separation)*mix(.613f,1.098f,seen):.311f;
            float plunge=ss(65.03f,65.83f,t)*ss(68.57f,67.89f,t);
            float western=ss(.317f,-.291f,proj.x);
            float h=g((theta-65.264f)*1.24f);
            float order=light.kind==2?1.066f+seen*.149f:light.kind==3?.393f+seen*.364f:.193f;
            float blue=ss(65.89f,66.59f,t)*ss(67.89f,67.09f,t);
            group*=mix(1.f,order,plunge*(.71f+.29f*western));
            group*=1.f+.357f*meridian*plunge*blue+.314f*h*plunge;
            group*=mix(1.f,.919f+.068f*western+.11f*blue*western,plunge);
            float horizon=ss(65.16f,65.86f,t)*ss(67.9f,67.48f,t);
            float arc=ss(.138f,.006f,seam(theta/5.6f));
            float spine=max(arc,meridian);
            group*=1.f+.276f*spine*horizon*ss(66.08f,66.87f,t);
            float occluded=ss(65.5f,66.42f,t)*ss(68.13f,67.27f,t);
            group*=1.f-occluded*.093f*(1.f-seen)*ss(.22f,-.57f,proj.x);
            strength*=mix(1.f,group,inspect);
            float lightFog=ss(-.211f,.496f,proj.x-.71f*proj.y);
            strength*=mix(1.f,.386f+1.048f*occlusion-.281f*lightFog,high);
            strength*=1.f+.111f*high*ss(.152f,-.517f,proj.x);
            strength*=1.f-.136f*high*ss(.206f,-.446f,proj.y)*ss(.27f,-.42f,proj.x);
            strength*=1.f-.21f*ss(65.12f,65.37f,t)*ss(66.39f,65.81f,t)*ss(-.33f,-.71f,proj.x);
        }else{
            strength*=1.f+.054f*cross+.26f*ss(66.f,67.f,t);
            strength*=1.f-.274f*ss(64.8f,65.34f,t)*ss(66.2f,65.47f,t);
        }
    }
    float2 uv=corner(v);
    float halo=(side?(close?94.f:57.f):14.2f)*r;
    float2 local=float2(mix(-halo,L+halo,uv.x),(uv.y*2.f-1.f)*halo);
    float2 axis=normalize(d+float2(.000001f,0));
    float2 point=p+axis*local.x+float2(-axis.y,axis.x)*local.y;
    Beam out;
    out.local=local;
    out.station=float4((point-f.globe.xy)/f.globe.z,0.f,0.f);
    if(close){
        // Each close group consists of four consecutive nozzles.
        uint baseIndex=i;
        for(int j=0;j<3 && baseIndex>0 && sources[baseIndex-1].spec.z==lat;j++)--baseIndex;
        float3 hub=normalize(sources[baseIndex].p.xyz+sources[baseIndex+3].p.xyz);
        float2 centre=project(toView(hub,turn),gl)-f.jitter.xy*f.jitter.zw;
        float2 delta=(point-centre)*57.29578f/size;
        out.station=float4(delta,dot(delta,axis),dot(delta,float2(-axis.y,axis.x)));
    }
    out.attr=float4(light.p.w,light.spec.w,size,lat);
    out.power=close?jetPower(max(0,int(lat)-6),t):float3(1.f);
    out.shape=float4(r,L,strength,t);
    out.pos=strength>.001f?clip2D(point):float4(-3,-3,0,1);
    return out;
}
fragment float4 beamFrag(Beam in [[stage_in]]){
    float r=in.shape.x,L=in.shape.y,t=in.shape.w;
    float2 q=in.local/r;
    bool side=in.attr.w>2.5f;
    float radius=length(q);
    float head=(g(radius)*1.45f+.32f*g(radius*.62f))*(side?.526f:1.f);
    float glow=(side?.14f:.10f)*g(radius*(side?.047f:.45f));
    if(side){
        float envelope=ss(66.16f,64.38f,t);
        glow=(glow+.043f*g(radius*.025f))*envelope;
        if(in.attr.w<=5.5f)glow*=.53f+.26f*ss(64.71f,65.07f,t);
        if(in.attr.w>5.5f)glow=(glow+.023f*g(radius*.043f)*envelope)*(.389f+.021f*ss(63.71f,64.46f,t));
    }
    float s=max(0.f,in.local.x/L);
    float tail=exp(-s*2.24f)*ss(1.04f,.68f,s)*ss(-1.5f,0.f,q.x);
    float beam=g(q.y/(.44f+1.1f*s))+.22f*g(q.y/(1.1f+2.1f*s));
    float shimmer=.78f+.22f*in.attr.x;
    float falloff=.349f*ss(68.63f,67.02f,t)+.043f;
    float line=(side?.406f:falloff)*tail*beam*shimmer;
    float outward=ss(66.89f,68.18f,t);
    float radial=ss(67.69f,69.44f,t);
    if(!side&&in.attr.w<1.5f)line*=.961f-.26f*g((t-66.62f)/.62f);
    if(side&&in.attr.w>5.5f){
        float recede=ss(63.27f,63.52f,t)*ss(64.87f,64.34f,t);
        float exit=in.attr.w>7.5f&&in.attr.w<8.5f?ss(63.47f,63.78f,t):1.f;
        line*=1.f-.476f*recede*exit;
        line*=1.f-.337f*ss(62.97f,63.164f,t)*ss(63.81f,63.44f,t)*ss(8.f,83.f,in.local.x);
        if(in.attr.w<6.5f)line*=1.f-.352f*ss(63.59f,63.8f,t);
    }
    if(!side)line*=.48f+.726f*in.attr.y;
    if(!side)line*=1.f-.58f*ss(66.61f,68.16f,t);
    if(in.attr.w>5.5f){
        float plume=ss(26.f,144.f,L);
        float body=exp(-max(0.f,q.x)*.025f)*ss(-17.f,.4f,q.x);
        line*=plume*.881f;
        line+=.053f*tail*g(q.y*.076f)*plume+.043f*body*g(q.y*.057f);
        head*=.886f;
        if(in.attr.w<6.5f)glow*=1.f+.589f*g((t-63.539f)/.204f);
        glow+=.085f*g(radius*.256f)*plume;
        line+=.028f*tail*g(q.y*.142f)*plume;
        if(in.attr.w<7.5f)line+=.086f*tail*plume*g((q.y-.43f)*.937f);
    }
    if(side)line+=.037f*g(q.y*.189f)*tail;
    if(!side){
        float rake=ss(64.f,64.35f,t)*ss(66.51f,65.32f,t);
        line*=1.f+.297f*rake;
        head*=1.f-.19f*rake;
        line+=.011f*rake*tail*g(q.y*.27f);
    }
    if(!side&&in.attr.w<1.5f)line+=.36f*tail*beam*ss(66.75f,67.96f,t)*ss(69.82f,68.3f,t);
    if(!side){
        float ring=.135f*ss(64.f,66.f,t)*ss(69.41f,66.93f,t)+.089f*g((t-66.21f)/.71f);
        glow+=.51f*ring*g(radius*.337f)*ss(.5f,1.3f,in.attr.w);
        head*=1.00f+.45f*ss(65.19f,65.82f,t)*ss(68.28f,67.26f,t);
    }
    if(!side){
        float cross=ss(65.f,65.64f,t)*ss(68.41f,67.36f,t);
        if(in.attr.w>1.5f)line*=1.f-.438f*cross*ss(4.1f,27.84f,in.local.x);
        float pass=ss(64.f,64.56f,t)*ss(66.6f,65.5f,t);
        line+=cross*.43f*beam*tail*g(in.local.x/11.9f);
        if(in.attr.w<1.5f){
            float halo=ss(64.97f,65.62f,t)*ss(68.38f,67.12f,t);
            line+=.063f*halo*tail*g(q.y*.424f);
            line*=1.f-.371f*halo*ss(.02f,.29f,s);
            glow+=.054f*halo*g(radius*.195f);
        }
        head*=1.f-.224f*cross;
        if(in.attr.w<1.5f){
            float pole=ss(65.37f,66.12f,t)*ss(68.31f,67.32f,t);
            line+=pole*.113f*tail*beam;
        }
        head*=1.f-.228f*ss(67.41f,69.41f,t);
        glow*=1.f-.46f*ss(67.71f,69.31f,t);
        glow+=.013f*ss(67.17f,68.76f,t)*g(radius*.218f);
        head*=1.f-.056f*pass;
        line*=1.f-.121f*pass;
    }
    if(!side){
        float pass=ss(64.04f,64.37f,t)*ss(68.01f,67.21f,t);
        float grazed=ss(64.84f,65.61f,t)*ss(67.7f,66.04f,t);
        float outside=ss(1.f,1.676f,in.attr.w);
        line*=1.f+pass*(outside*.415f+.143f);
        float fin=g(q.y/.791f)*exp(-max(0.f,q.x)*.137f)*ss(-1.37f,.01f,q.x);
        line+=outside*pass*.318f*fin;
        head*=1.f-.341f*pass;
        head+=.471f*grazed*g(q.y/.838f)*g((q.x-1.06f)/2.53f);
        float weather=(1.f-in.attr.x)*(.35f+.65f*in.attr.y);
        float trailY=q.y+(.35f-in.attr.x)*.214f*q.x;
        float fleck=g(trailY/.964f)*ss(-1.1f,.31f,q.x)*exp(-q.x*.079f);
        line+=weather*outside*pass*.258f*fleck;
        if(in.attr.w>1.5f){
            float first=ss(63.94f,64.37f,t)*ss(65.71f,64.938f,t);
            glow*=.701f;
            glow+=first*(.098f*g(radius*.151f)+.023f*g(q.y*.226f)*tail);
            head*=1.f-.162f*first;
            line*=1.f-.138f*first;
            head*=1.f-.116f*first;
            float braid=ss(64.1f,64.56f,t)*ss(65.92f,65.3f,t);
            line+=.361f*g(q.y/.38f)*g(q.x*.059f)*ss(-1.f,.087f,q.x)*braid;
            line*=1.f-.173f*braid*ss(.063f,.201f,s);
            glow+=.026f*first*g(radius*.216f);
            line*=1.f-.329f*first*ss(9.f,32.f,in.local.x);
            float lateral=ss(64.12f,64.56f,t)*ss(66.37f,65.41f,t);
            line*=1.f-.243f*lateral-.352f*pass*ss(65.81f,66.66f,t);
            head*=1.f+.376f*ss(65.76f,66.78f,t)*ss(68.36f,67.78f,t);
            float arc=g(q.y/.77f)+.133f*g(q.y*1.14f);
            float root=ss(-.86f,.08f,q.x);
            line+=outward*root*(.361f-.097f*radial)*arc*exp(-.105f*abs(q.x))*ss(1.06f,.56f,s);
            head*=1.f-.197f*outward;
            line*=1.f-.39f*outward;
        }else{
            head*=1.f+.111f*radial;
            line+=.28f*radial*g(q.x*.296f)*g(q.y*.937f)*ss(-1.f,0.f,q.x);
            line+=.139f*radial*tail*beam;
        }
    }
    if(!side){
        float rise=ss(64.31f,64.82f,t)*ss(65.83f,65.16f,t);
        float thin=g(q.y/(.461f-.173f*rise))*ss(-.937f,.09f,q.x)*ss(1.034f,.62f,s);
        if(in.attr.w>1.5f){
            float arc=ss(65.53f,66.42f,t)*ss(68.69f,68.14f,t);
            head*=1.f-.293f*rise-.25f*arc;
            glow*=1.f-.38f*rise;
            line+=rise*.787f*thin*exp(-2.64f*s);
            float handover=ss(64.3f,64.77f,t)*ss(65.76f,65.08f,t);
            head*=1.f-.34f*handover;
            line*=1.f-.353f*handover*ss(.237f,.52f,s);
            line*=1.f+.22f*handover*ss(.73f,.24f,abs(q.y));
            float launch=ss(64.01f,64.28f,t)*ss(65.13f,64.69f,t);
            float halo=ss(64.43f,64.78f,t)*ss(65.67f,65.09f,t);
            float gap=ss(64.042f,64.43f,t)*ss(65.337f,65.01f,t);
            line*=1.f-.27f*launch*ss(.169f,.73f,abs(q.y));
            head*=1.f-.322f*gap;
            line+=.634f*g(q.y/.211f)*ss(-1.f,0.f,q.x)*exp(-1.72f*s)*ss(1.f,.729f,s)*launch;
            float offset=q.y+.144f*q.x*(in.attr.y-.5f);
            line+=.073f*g(offset*.584f)*g(q.x*.069f)*gap;
            line*=1.f-.186f*gap;
            line+=.19f*thin*gap*ss(1.f,.22f,s);
            float streak=ss(64.17f,64.54f,t)*ss(65.27f,64.92f,t);
            glow+=.022f*streak*g(q.y*.19f)*g((q.x-.76f)*.179f);
            line+=.012f*g(q.y*.143f)*g((q.x-4.f)*.117f)*halo;
            glow+=.041f*handover*g(radius*.266f);
            float trail=ss(65.01f,65.5f,t)*ss(67.15f,66.4f,t);
            float reflected=g((q.y+.264f*q.x*(.07f+.93f*in.attr.x))*.87f);
            float core=ss(-.41f,2.f,q.x)*ss(18.f+39.f*in.attr.y,0.f,q.x);
            line+=.43f*reflected*trail*core*(.49f+.46f*in.attr.y);
            line+=.037f*trail*core*g((q.y+.49f*q.x*(in.attr.y-.5f))*.317f);
            line*=1.f-.16f*trail;
            line+=arc*.524f*thin*exp(-2.37f*s);
            line*=1.f-.148f*arc*ss(.221f,.54f,s);
            line+=.182f*radial*tail*g(q.y/.799f);
            head*=1.f-.082f*radial;
        }else{
            float center=ss(65.14f,65.74f,t)*ss(67.61f,66.72f,t);
            float fade=ss(65.8f,66.52f,t)*ss(68.63f,67.94f,t);
            head*=1.f-.281f*center-.222f*rise;
            glow*=1.f-.341f*center-.27f*rise;
            line+=thin*(1.12f*rise+.879f*center)*exp(-4.76f*s);
            float doublet=g((q.y-1.18f)/.487f)+g((q.y+1.18f)/.487f);
            line+=.183f*doublet*tail*center;
            head*=1.f-.413f*center;
            float stretch=ss(65.34f,65.89f,t)*ss(67.89f,66.71f,t);
            float shock=ss(-2.f,.1f,q.x)*ss(.44f,.11f,s);
            line+=.141f*g(q.y/.487f)*shock*stretch;
            line*=1.f-.321f*stretch*ss(.079f,.219f,s);
            float coreTop=ss(65.33f,65.82f,t)*ss(68.45f,67.97f,t);
            line*=1.f-.174f*coreTop;
            head*=1.f-.268f*coreTop;
            float ripple=cos(q.x*.145f+in.attr.x*37.f)*cos(q.x*.237f+in.attr.y*7.f);
            line*=1.f+.467f*ripple*coreTop;
            glow+=.017f*center*g(radius*.149f);
            line*=1.f-(.39f*center+.231f*fade)*ss(.08f,.37f,s);
            line+=fade*.158f*thin*g(in.local.x/4.82f);
        }
    }
    if(!side && in.attr.w<1.5f) {
        float skim=ss(64.81f,65.26f,t)*ss(68.83f,67.8f,t);
        float flare=ss(66.9f,65.71f,t);
        float core=in.attr.w<.5f ? 1.35f:1.f;
        float jet=g(in.local.y/max(.138f,.312f*r))+.039f*g(in.local.y/max(.37f,1.4f*r));
        float taper=ss(-1.52f,.12f,q.x)*ss(1.01f,.72f,s)*exp(-1.95f*s);
        float direct=ss(65.34f,65.937f,t)*ss(68.011f,67.33f,t);
        float front=ss(67.26f,68.12f,t)*ss(69.24f,68.48f,t);
        float range=.739f+.483f*in.attr.x;
        float phase=ss(66.23f,66.819f,t);
        float streak=g(in.local.y/max(.254f,.512f*r))*g((in.local.x-.23f)/(.96f+range*1.32f));
        float stream=jet*core*taper*(.67f+.238f*flare)*range;
        stream*=1.f+direct*(.094f-.414f*ss(.07f,.367f,s));
        stream+=.048f*direct*g(in.local.y/.72f)*taper;
        stream+=.074f*core*direct*g(in.local.y/.572f)*g(in.local.x/4.7f);
        stream+=streak*core*direct*(.417f-.22f*phase)*(.37f+in.attr.y);
        float cross=ss(65.22f,65.62f,t)*ss(67.58f,66.55f,t);
        line=mix(line,stream,skim*(.723f+.247f*cross));
        head*=1.f-skim*(.176f+.31f*flare)+.089f*direct-.399f*front;
        glow*=1.f-skim*(.275f+.361f*flare)+.281f*direct;
        glow+=.026f*skim*g(q.y*.314f)*g(q.x*.117f);
        glow+=.015f*direct*g(in.local.y*.898f)*g(in.local.x*.272f);
    }else if(!side){
        float dense=ss(64.26f,64.63f,t)*ss(67.19f,66.52f,t);
        float grazing=ss(64.31f,64.61f,t)*ss(65.97f,65.27f,t);
        head*=1.f-.064f*dense;
        line*=1.f-.138f*dense-.093f*grazing;
        glow+=.043f*dense*g(q.y*.316f)*g(q.x*.091f);
        float western=ss(.253f,-.539f,in.station.x);
        float turn=ss(65.687f,66.172f,t)*ss(68.23f,67.62f,t);
        float compact=turn*(.121f+.799f*western);
        line*=1.f-compact*(.412f+.179f*ss(1.7f,11.6f,L));
        glow*=1.f-.276f*compact;
        head+=compact*(.356f*g(radius*.812f)+.042f*g(radius*.37f));
    }
    float3 c=(head*float3(.87,1,1.08)+glow*float3(.477,.724,.94)+line*float3(.49,.77,1))*in.shape.z;
    if(side){
        c=mix(c,float3(c.g*.934f,c.g,c.b),.276f*ss(63.04f,63.46f,t)*ss(65.71f,64.94f,t));
        c+=float3(.281,.167,.073)*(head+.51f*glow+.38f*line)*in.shape.z;
        if(in.attr.w>5.5f){
            float tone=ss(62.79f,63.16f,t)*ss(65.19f,64.38f,t);
            float pressure=ss(11.f,131.f,L);
            float plenum=g(q.y*.064f)*ss(-11.f,9.f,q.x)*exp(-abs(q.x)*.019f);
            float pocket=g((q.x-11.8f)*.037f)*g(q.y*.036f);
            float bank=in.attr.w;
            float source=bank<6.5f?1.342f:bank<7.5f?1.19f:bank<8.5f?.814f:.755f;
            // Ice haze under the nozzle reflects both the source and the
            // first part of each jet. It reduces peak contrast around them.
            float nip=ss(62.89f,63.24f,t)*ss(64.41f,63.95f,t);
            float fogged=ss(64.19f,63.73f,t)*ss(62.73f,63.41f,t);
            c*=1.f-.21f*nip*g(radius*.172f);
            float3 scatter=float3(.451,.786,.851);
            float core=g(radius*.163f);
            float soft=g(radius*.092f);
            float lens=ss(62.57f,63.11f,t)*ss(65.17f,64.52f,t);
            float flare=g(q.y*.261f)*g((q.x-1.414f)*.193f)*ss(63.98f,63.33f,t);
            c+=float3(.451,.797,.937)*flare*.114f*lens*in.shape.z;
            c+=scatter*lens*in.shape.z*((.024f+.086f*fogged)*core+(.021f+.011f*fogged)*soft);
            c-=float3(.35,.63,.81)*.0117f*nip*in.shape.z*g(radius*.033f);
            float fan=g(q.y*.062f)*g((q.x-28.6f)*.032f);
            c+=float3(.428,.681,.802)*fan*ss(43.f,196.f,L)*.0264f*in.shape.z*tone;
            c+=float3(.287,.528,.67)*.012f*in.shape.z*g(radius*.032f)*ss(63.28f,63.78f,t)*ss(64.64f,64.23f,t);
            c-=float3(.521,.766,.871)*.024f*in.shape.z*g(radius*.053f)*ss(63.88f,64.35f,t)*ss(65.16f,64.59f,t);
            float exhaust=source*tone*(.036f*plenum*pressure+.013f*pocket);
            float engine=ss(62.88f,63.14f,t)*ss(64.59f,63.95f,t);
            float halo=(.57f*pressure+.43f)*g((q.x-22.f)*.031f)*g(q.y*.043f);
            float bank0=bank<6.5f?1.61f:bank<7.5f?1.f:.759f;
            float spindle=g(q.y*.071f)*ss(0.f,15.f,q.x)*exp(-.0067f*max(0.f,q.x));
            c+=float3(.401,.769,1.f)*(exhaust+engine*(.017f*halo+.021f*spindle*pressure)*bank0)*in.shape.z;
            c*=mix(float3(1),float3(1.073f,.958f,.924f),tone);
            float aura=g(radius*.022f)*ss(65.89f,64.5f,t);
            float dusk=ss(63.56f,63.98f,t);
            c+=float3(.245,.512,.749)*aura*(.022f+.033f*dusk)*in.shape.z;
            c+=float3(.16,.316,.48)*g(q.y*.042f)*tail*.029f*in.shape.z;
            c+=float3(.421,.686,.91)*in.shape.z*ss(64.34f,63.91f,t)*g(q.y*.022f)*(.041f*tail+.016f*g(radius*.019f));
        }
    }
    if(in.attr.w>5.5f){
        float tailFraction=ss(2.f,24.f,q.x)*g(q.y*.058f);
        float rimFraction=ss(8.9f,33.f,radius)*(1.f-tailFraction);
        float3 optical=float3(1.f-rimFraction-tailFraction,tailFraction,rimFraction);
        c*=dot(optical,in.power);
        float reach=ss(62.77f,63.08f,t)*ss(64.91f,64.49f,t);
        float2 uv=in.station.xy;
        float angular=length(uv);
        float direct=ss(17.f,61.f,L);
        float endOn=ss(63.6f,63.97f,t);
        float pool=g(1.29f*angular);
        float shawl=g(angular*.91f);
        float fine=g(q.y*.219f)*g((q.x-2.7f)*.129f);
        float halo=(g((q.x-1.77f)*.181f)*g(q.y*.349f)+.26f*fine);
        float mist=(.108f+.11f*direct)*halo*in.shape.z;
        float pressure=g((uv.x-.434f)*1.649f)*g(uv.y*.94f);
        float rim=g((angular-.786f)*2.37f);
        float leak=(.046f*shawl+.123f*pool+.093f*pressure+.121f*endOn*rim);
        float3 splash=float3(.836,.889,.899)*mist;
        float plate=g((uv.x+.578f)*2.907f)*g(uv.y*1.289f);
        c*=1.f-reach*(.74f*leak+.249f*direct*g(q.y*.421f)*g(q.x*.067f));
        c+=reach*(splash+in.shape.z*float3(.479,.794,.964)*(.009f*rim+.014f*plate));
        c*=mix(float3(1.f),float3(1.061,.954,.909),reach*shawl);
        // Redirect a fraction of the downwind flux into the ice bank
        // behind the engine. This lobe rotates with the nozzle axis.
        float2 upwind=in.station.zw;
        float lamp=ss(7.f,104.f,L);
        float behind=g((upwind.x+.512f)*4.041f)*g(upwind.y*1.231f);
        float mistTrail=g((upwind.x+.963f)*1.248f)*g(upwind.y*.812f);
        float push=g((upwind.x-.818f)*1.127f)*g(upwind.y*.913f);
        float boost=ss(63.186f,63.365f,t)*ss(63.84f,63.596f,t)*(1.f-ss(6.f,7.f,in.attr.w));
        float bloomBack=.047f*behind+.0024f*mistTrail;
        float low=ss(63.84f,64.124f,t);
        float3 ice=float3(.567,.829,1.047);
        c*=1.f-reach*lamp*push*(.137f+.076f*low-.159f*boost);
        float stream=ss(9.f,3.5f,radius)*exp(-abs(q.y)*.573f)*g(q.x*.142f);
        c+=reach*in.shape.z*float3(.987,1,.86)*(.003f*pool+.061f*stream+.0084f*boost*shawl);
        c*=1.f-.121f*reach*ss(3.29f,.71f,radius)*g(q.y*.493f);
        c+=reach*lamp*bloomBack*ice*in.shape.z;
        c+=reach*lamp*mistTrail*.008f*float3(.613,.866,.971)*low;
        float plume=ss(4.5f,2.f,abs(in.attr.w-7.f))*ss(63.92f,63.7f,t);
        float centreLight=g(length(uv+float2(.284,.066))*2.062f);
        float rimCut=g((uv.x-.54f)*3.286f)*g(uv.y*1.596f);
        c*=1.f-reach*.127f*rimCut*plume;
        c+=reach*in.shape.z*float3(.72,.849,.941)*(.020f*centreLight+.008f*behind)*plume;
        float turn=ss(63.593f,63.812f,t)*ss(64.679f,64.163f,t);
        float backwash=g((uv.x-1.067f)*1.031f)*g(uv.y*.946f);
        c+=reach*turn*backwash*.015f*float3(.374,.728,1.f);
        c*=1.f-.063f*turn*g((uv.x+.861f)*1.076f)*g(uv.y*.911f);
    }
    if(!side && t>65.64f && t<69.f){
        float rim=ss(.861f,1.033f,length(in.station.xy))*ss(.03f,.57f,in.station.x);
        c*=1.f-.975f*rim*ss(65.64f,66.28f,t)*ss(69.f,67.88f,t);
    }
    if(!side && t>67.84f){
        float late=ss(67.84f,69.49f,t);
        c*=1.f-late*(in.attr.w<1.5f?.196f:.079f);
    }
    return float4(c,0);
}
