// The chart follows the curved planet through the terminator. Resolution
// is highest on the side that the camera passes at very low altitude.
constant float2 frontSun=float2(-1.76,.974);
inline float3 frontUVW(float3 p,float h){
    float2 xy=p.xy-frontSun*(h-.8f);
    float x=xy.x/39.f;
    float y=log(max(.01f,1.f+(-xy.y-11.f)*.023f))/2.226f;
    return float3(.5f+.5f*x,y,(h-.17f)/1.57f);
}
inline float3 frontShape(float2 q){
    int2 bin=int2(floor(q/float2(3,4)))+int2(18,95);
    if(any(bin<0)||any(bin>=int2(36,95)))return float3(0);
    int ix=bin.x+bin.y*36;
    float a=0, height=.83f, radius=.22f;
    int stop=billowIndex[ix+1];
    for(int i=billowIndex[ix];i<stop;i++){
        float4 v=float4(billows[billowIDs[i]])*float4(.005,.0125,.001,.002);
        float2 d=q+frontSun*(v.z-.8f)-v.xy;
        float angle=.26f+.18f*sin(v.x*.186f+v.y*.147f);
        d=rot(d,angle)/max(.232f,min(4.26f,v.w));
        float r=dot(d*d,float2(.241,1.079));
        float amt=max(0.f,1.f-(.727f+.11f*ss(1.f,3.31f,v.w))*r);
        height=mix(height,v.z,amt/(amt+a+.0001f));
        radius=mix(radius,min(.391f,.132f+.118f*v.w),amt/(amt+a+.0001f));
        a+=amt;
    }
    return float3(a,height,radius);
}
kernel void weatherFront(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],
                         uint2 id [[thread_position_in_grid]]){
    float2 uv=(float2(id)+.5f)/float2(dst.get_width(),dst.get_height());
    float2 q=float2(78.f*(uv.x-.5f),-11.f-(exp(uv.y*2.226f)-1.f)/.023f);
    float spread=.57f+.0053f*abs(q.y);
    float3 p=float3(q/(float2(1.64,1.039)*spread),37.212f);
    float3 bend=turbulence(vol,p*.63f);
    float3 tips=turbulence(vol,p*2.23f+bend);
    float2 slot=q+spread*(bend.xy*1.27f+tips.yz*.657f);
    float3 cloud=frontShape(slot);
    float night=ss(-92.f,-172.f,q.y);
    float4 crest=nightFront(q+(slot-q)*.309f);
    float lift=mix(cloud.x,.185f*cloud.x+crest.x*1.21f,night);
    float alpha=ss(.016f,1.083f,lift);
    float wide=ss(.27f,2.223f,lift);
    float h=cloud.y+.133f*bend.z+.072f*tips.z+.06f*wide;
    float r=cloud.z*(.833f+.21f*wide);
    float sharp=night*ss(.061f,.74f,crest.x);
    h=mix(h,crest.y+.162f*bend.z+.117f*tips.z+.093f*crest.x,sharp);
    r=mix(r,min(.324f,.116f+.061f*crest.z),sharp);
    float vapor=0.f;
    float dh=1.57f/float(dst.get_depth());
    float3 mid=p*(.613f+.536f*night)+1.77f*bend+1.36f*tips+9.f;
    for(int i=int(dst.get_depth())-1;i>=0;i--){
        float z=.17f+(float(i)+.5f)*dh;
        float dist=(z-h)/r;
        float density=0.f;
        if(alpha>0.f&&abs(dist)<1.47f){
            float3 a=mid+float3(frontSun*(z-.8f)/spread,dist*1.14f);
            float field=fbm(vol,a*1.56f,5,.611f);
            float strat=fbm(vol,turn(a)*6.39f+bend*.511f,3);
            float body=alpha*(.721f+.12f*wide)+(.69f+.323f*night)*field+(.306f+.194f*night)*strat-.65f*dist*dist;
            density=ss(.173f,.744f,body)*ss(1.42f,1.07f,abs(dist))*ss(1.727f,1.59f,z);
        }
        float sun=exp(-vapor-density*.224f);
        dst.write(float4(density,sun,0,1),uint3(id,i));
        vapor+=density*dh*9.24f;
    }
}
// Front-to-back transport with the finite ray/atmosphere intersection.
inline float3 oceanWeather(float3 ground,float2 pix,constant Frame& f,Volume vol,Volume field){
    float t=f.screen.z;
    float2 st=pix-float2(480,252);
    float3 eye=f.shoreOrigin.xyz;
    float3 ray=normalize(f.shoreW.xyz*f.shoreOrigin.w+st.x*f.shoreU.xyz+st.y*f.shoreV.xyz);
    float3 rel=eye-earthO;
    float b=dot(rel,ray);
    float D=b*b-dot(rel,rel)+earthR*earthR;
    if(D<0.f)return ground;
    float enter=-b-sqrt(D+3309.f);
    float limit=-b-sqrt(D+341.f);
    float3 p=eye+ray*(.48f*enter+.52f*limit);
    float radius=ss(-16.f,-36.f,p.y)*ss(-359.f,-298.f,p.y)*ss(38.f,28.f,abs(p.x));
    if(radius<.001f)return ground;
    float tDay=ss(58.26f,55.94f,t);
    float intensity=ss(54.94f,55.54f,t)*ss(60.71f,59.72f,t);
    float light=.319f+.681f*tDay+.153f*ss(57.47f,58.17f,t)*ss(60.13f,58.84f,t);
    float3 lit=float3(.782,.845,.863)*light;
    lit*=1.f-.24f*ss(57.39f,58.04f,t)*ss(60.46f,59.74f,t);
    float3 shade=mix(float3(.051,.084,.139),float3(.129,.228,.29),tDay)*light;
    int n=f.screen.w>=11.f?41:28;
    float ds=(limit-enter)/float(n);
    float start=hash(floor(pix*f.screen.xy/float2(960,504))+.156f);
    float tr=1.f;
    float3 sum=0;
    for(int i=0;i<n;i++){
        float3 pos=eye+ray*(enter+ds*(float(i)+.1f+.79f*start));
        float h=length(pos-earthO)-earthR;
        float2 cloud=field.sample(linearClamp,frontUVW(pos,h)).rg;
        float a=1.f-exp(-ds*cloud.x*2.47f);
        sum+=tr*a*mix(shade,lit,pow(cloud.y,1.f+1.76f*ss(-97.f,-203.f,p.y)));
        tr*=1.f-a;
    }
    return mix(ground,ground*tr+sum,intensity*radius*(.709f+.234f*ss(57.36f,58.84f,t))*ss(60.94f,60.06f,t));
}
