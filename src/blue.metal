// The last weather field before the first nozzle passes the camera.
// The main light follows the visible limb. The shadow coordinate is
// sheared so a single sweep at each (u,v) integrates extinction.
constant float2 blueSun=float2(-.61f,1.173f);
inline float2 bluePatch(float2 q){
    int2 bin=int2(floor(q/float2(3,4)))+int2(16,120);
    if(any(bin<0)||any(bin>=int2(24,54)))return float2(0,.76f);
    int ix=bin.x+24*bin.y;
    float mass=0;
    float level=.77f;
    float spin=.19f+.943f*ss(-349.f,-414.f,q.y)-.47f*ss(-421.f,-464.f,q.y);
    int last=deckHeadIndex[ix+1];
    for(int i=deckHeadIndex[ix];i<last;i++){
        float4 p=float4(deckHeads[deckHeadIDs[i]])*float4(.005,.02,.001,.002);
        float2 xy=rot(q+blueSun*(p.z-.8f)-p.xy,spin+.241f*sin(.43f*p.x+.53f*p.y));
        float a=saturate(1.f-dot(xy*xy,float2(.247,.811))/(p.w*p.w));
        level=mix(level,p.z,a/(.001f+a+mass));
        mass+=a;
    }
    return float2(mass,level);
}
inline float4 nightBands(float2 q){
    float4 r=float4(0,.76,.63,0);
    float s=-q.y;
    if(s<364.f){
        r=nightFront(q);
        shelfArc(r,q,-17.3,336.9,7.4,.611,.19,-.08,.71);
        shelfArc(r,q,-4.6,339.6,5.1,1.13,.72,-.37,1.1);
        shelfArc(r,q,-14,345.9,4.4,.423,.35,.21,1.12);
        shelfArc(r,q,-11,347.4,4.1,.469,.64,.63,1.17);
        shelfArc(r,q,-10,349.9,4.1,.584,.48,-.41,.91);
        shelfArc(r,q,-7,352.6,3.9,.681,.21,.84,.87);
        shelfArc(r,q,-1.9,354.3,4.8,1.07,.37,.85,.63);
        shelfArc(r,q,-23.4,357.6,8.1,.785,.11,1.37,.539);
        shelfArc(r,q,-9,357.9,5.6,1.07,.024,.79,.66);
        shelfArc(r,q,1.63,358.3,6.66,1.05,.62,-.638,.8,.81);
        shelfArc(r,q,-25.9,362,7.26,1.96,.73,.516,.69,.86);
    }
    if(s>354.f&&s<405.f){
        shelfArc(r,q,-26.2,361.4,8.3,2.46,.694,-.171,.77);
        shelfArc(r,q,-11.8,365.7,10.8,1.04,-.017,.244,.63);
        shelfArc(r,q,-22.2,371.9,9.37,.836,.311,-.694,.73);
        shelfArc(r,q,-27.9,377.4,6.21,1.16,-.413,-.817,.68);
        shelfArc(r,q,-7.5,380.73,4.7,.83,.823,.714,.639);
        shelfArc(r,q,-20.6,385.87,8.37,2.34,.718,1.482,.741);
        shelfArc(r,q,-23.2,389.61,9.8,1.67,.39,.57,.783);
        shelfArc(r,q,-13.34,395.71,8.08,2.48,-.6,.614,.91);
    }
    if(s>383.f&&s<427.f){
        shelfArc(r,q,-24.21,391.4,5.17,1.86,.37,1.291,.79);
        shelfArc(r,q,-17.45,398.6,8.2,3.69,1.56,.13,.772);
        shelfArc(r,q,-21.9,399.7,5.34,1.69,1.89,.625,.721);
        shelfArc(r,q,-19.6,405.38,3.87,1.13,2.41,.617,.825);
        shelfArc(r,q,-8.9,401.77,8.06,1.807,.478,.114,.791);
        shelfArc(r,q,-6.6,398.16,4.32,1.323,1.86,.76,.671);
        shelfArc(r,q,-22.48,409.63,2.446,.768,-.313,.211,.81);
        shelfArc(r,q,-30.83,419.67,5.94,.794,.614,.199,.71);
        shelfArc(r,q,-12.2,416.7,4.16,1.071,1.372,-.172,.93);
        shelfArc(r,q,-9.7,418.2,3.24,1.06,1.81,.172,.78);
    }
    if(s>412.f){
        shelfArc(r,q,-6.63,423.7,6,1.978,1.11,1.83,.73);
        shelfArc(r,q,-5.79,426.23,6,.938,1.49,1.33,.83);
        shelfArc(r,q,-4.33,423.4,4.87,1.73,2.17,.413,.716);
        shelfArc(r,q,-13.3,423,4.7,.43,.052,.298,.669);
        shelfArc(r,q,-.94,432.86,4.42,1.731,1.918,1.331,.67);
        shelfArc(r,q,-25.94,434.74,5.9,2.374,1.611,.189,.611);
        shelfArc(r,q,-15.08,434.04,3.61,.78,.714,.649,.632);
        shelfArc(r,q,-14.27,438.16,5.13,2.37,.829,-.927,.669);
        shelfArc(r,q,-12.41,442.34,5.63,.521,2.48,-1.9,.737);
        shelfArc(r,q,1.7,442.9,3.78,1.3,2.441,1.214,.616);
        shelfArc(r,q,-21.9,449.17,6.267,.841,1.54,.337,.47);
        shelfArc(r,q,-12.78,456.97,5.99,.857,.384,-1.291,.72);
        shelfArc(r,q,-31.38,458.17,8.41,1.71,1.079,1.96,.617);
        shelfArc(r,q,-6.13,464.8,5.87,.614,1.22,.846,.623);
    }
    return r;
}
kernel void blueWeather(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],
                        uint2 id [[thread_position_in_grid]]){
    float2 uv=(float2(id)+.5f)/float2(dst.get_width(),dst.get_height());
    float2 q=float2(70.f*uv.x-47.f,-278.f-204.f*uv.y);
    float3 pos=float3(q*float2(.841,1.217),13.619f);
    float3 gust=turbulence(vol,pos*.583f);
    float3 fine=turbulence(vol,pos*1.423f+gust*.76f);
    float2 offset=gust.xy*.91f+fine.xy*.447f;
    float2 cloud=bluePatch(q+.207f*offset);
    float4 band=nightBands(q+offset*(.477f+.441f*ss(-329.f,-401.f,q.y)));
    float h=mix(band.y,cloud.y,ss(.041f,1.14f,cloud.x))+.071f*gust.z+.045f*fine.z;
    float broad=ss(.124f,1.06f,band.x+.326f*cloud.x);
    float deep=ss(.169f,1.13f,cloud.x+.62f*band.x);
    float thick=.081f+.139f*broad+.111f*deep;
    float dz=1.493f/float(dst.get_depth());
    float sum=0.f;
    for(int i=int(dst.get_depth())-1;i>=0;i--){
        float level=.059f+(float(i)+.5f)*dz;
        float z=(level-h)/thick;
        float rho=0;
        if((broad+deep)>.003f&&abs(z)<1.33f){
            float3 p=pos+1.37f*gust+1.43f*fine+float3(blueSun*(level-.8f),z*.95f);
            float cloudlets=fbm(vol,p,5,.592f);
            float strands=fbm(vol,turn(p)*4.233f+1.113f*gust,4,.63f);
            float surface=deep*.413f+broad*.461f+1.041f*cloudlets+.526f*strands;
            rho=ss(.138f,.837f,surface-z*z*.684f)*ss(1.28f,.837f,abs(z));
        }
        float sun=exp(-sum-.241f*rho);
        dst.write(float4(rho,sun,0,1),uint3(id,i));
        sum+=rho*dz*11.82f;
    }
}
inline float3 blueCrossing(float3 base,float2 pix,constant Frame& f,Volume vol,Volume field){
    float t=f.screen.z;
    float2 st=pix-float2(480,252);
    float3 eye=f.shoreOrigin.xyz;
    float3 ray=normalize(f.shoreW.xyz*f.shoreOrigin.w+st.x*f.shoreU.xyz+st.y*f.shoreV.xyz);
    float3 rel=eye-earthO;
    float b=dot(rel,ray);
    float D=b*b-dot(rel,rel)+earthR*earthR;
    if(D<0.f||b>=0.f)return base;
    float enter=-b-sqrt(D+earthR*3.107f);
    float exit=-b-sqrt(D+earthR*.118f);
    float3 center=eye+ray*((enter+exit)*.5f);
    float radius=ss(-279.f,-310.f,center.y)*ss(-481.f,-458.f,center.y)*ss(22.f,14.f,center.x)*ss(-46.f,-39.f,center.x);
    if(radius<.001f)return base;
    float night=ss(60.12f,60.98f,t);
    float pass=ss(59.863f,60.606f,t)*ss(63.222f,62.614f,t);
    float2 plot=center.xy;
    float3 flow=float3(plot*.217f,13.16f);
    float3 curl=turbulence(vol,flow*.821f);
    float3 detail=turbulence(vol,flow*4.717f+curl);
    float curlB=fbm(vol,flow*1.268f+.957f*curl+.618f*detail,5,.582f);
    float flare=ss(59.914f,60.689f,t)*ss(61.628f,60.949f,t);
    float late=ss(61.384f,62.266f,t);
    float3 warm=float3(.829,1.08,1.191);
    float3 veil=float3(.001,.023,.029)+float3(.018,.049,.061)*ss(-.067f,.364f,curlB+.183f*curl.y);
    float3 color=mix(base,veil,.417f+.28f*night);
    float3 lit=warm*(.245f+.099f*ss(-355.f,-299.f,plot.y)+.113f*ss(-375.f,-430.f,plot.y));
    lit*=.834f+.266f*ss(-17.f,11.f,plot.x);
    float moon=ss(62.38f,61.85f,t);
    float lower=ss(531.f,67.f,pix.y);
    lit*=1.f+moon*(.241f-.094f*late+.276f*lower-.199f*g((t-60.83f)/.266f));
    lit*=1.f-.164f*g((t-61.81f)/.22f);
    lit*=1.f-.101f*ss(62.31f,62.77f,t);
    float3 shade=float3(.001,.014,.019);
    float tr=1;
    float3 sum=0;
    int steps=f.screen.w>=11?34:23;
    float dt=(exit-enter)/float(steps);
    float offset=hash(floor(pix*f.screen.xy/float2(960,504))+.291f);
    for(int i=0;i<steps;i++){
        float3 pos=eye+ray*(enter+dt*(float(i)+.083f+.84f*offset));
        float h=length(pos-earthO)-earthR;
        float2 q=pos.xy-blueSun*(h-.8f);
        float3 uv=float3((q.x+47.f)/70.f,(-278.f-q.y)/204.f,(h-.059f)/1.493f);
        float2 cloud=field.sample(linearClamp,uv).rg;
        float a=1.f-exp(-dt*cloud.x*3.1f);
        sum+=tr*a*mix(shade,lit,pow(cloud.y,2.3f));
        tr*=1.f-a;
    }
    float3 result=color*tr+sum;
    float r=length(pix-float2(47,27));
    float limb=ss(563.f,67.f,r);
    result+=float3(.007,.016,.031)*limb*(.706f+.448f*late+.141f*flare);
    float low=ss(56.f,388.f,pix.y);
    float tail=ss(60.87f,61.58f,t);
    float body=ss(61.48f,62.09f,t);
    result*=1.f-.32f*low-.19f*tail+.129f*body;
    result*=float3(.856f,.961f,.976f);
    result-=float3(.0047f,.0014f,.0017f)*(1.f+.67f*low);
    result+=float3(.001f,.0041f,.004f)*body;
    float nose=g((pix.x-67.f)/302.f)*ss(231.f,19.f,pix.y);
    result+=float3(.008,.011,.016)*nose*ss(62.84f,62.71f,t);
    result+=float3(.011,.014,.017)*g((t-61.864f)/.331f)*nose;
    result+=float3(.003,.005,.006)*g((t-61.703f)/.318f)*low;
    float amount=radius*pass*(.811f+.16f*night);
    amount*=1.f-ss(62.618f,62.983f,t)*ss(256.f,816.f,pix.x);
    amount*=1.f-.21f*ss(61.11f,61.64f,t)*ss(62.23f,61.98f,t);
    amount*=1.f-.43f*(1.f-night)*limb;
    float3 shaded=mix(base,result,amount);
    float nightfall=ss(59.87f,60.308f,t)*ss(62.931f,62.66f,t);
    float nightSide=nightfall*(.31f+.69f*low);
    shaded.x-=.0093f*nightSide;
    shaded.z-=.00143f*nightSide;
    shaded+=float3(.003,.007,.007)*g((t-61.595f)/.571f)*ss(389.f,112.f,pix.y);
    return max(float3(0),shaded);
}
