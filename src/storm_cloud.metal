// Polar storm. The orthogonal axes below are degrees of arc on a unit
// sphere. The third axis increases with height above the planetary surface.
constant float2 stormSun=float2(1.41f,-1.96f);
constant float stormDepth=.406f;
inline float2 polarRegion(float3 n){
    return float2(94.f-acos(clamp(n.z,-1.f,1.f))*57.29578f,atan2(-n.y,-n.x)*57.29578f);
}
inline float2 iceMass(float2 q){
    int2 cell=int2(floor(q))+int2(0,24);
    if(any(cell<0)||any(cell>=int2(32,48)))return float2(0,.161f);
    int bin=cell.x+32*cell.y;
    float2 masses=0;
    for(int i=stormOffsets[bin];i<stormOffsets[bin+1];++i){
        float4 p=float4(stormCells[stormIDs[i]])*float4(.001,.001,.0001,.0001);
        float2 d=q+stormSun*(p.z-.161f)-p.xy;
        float w=.97f*sin(p.x*.413f+p.y*.66f)+.23f*sin(p.y*1.61f);
        d=rot(d,w);
        float r=p.w+.044f;
        float a=saturate(1.f-dot(d*d,float2(.438f,1.31f))/(r*r));
        float m=a*(1.13f-a*.21f)*(.457f+.533f*ss(.506f,.09f,p.w));
        masses+=float2(m,m*p.z);
    }
    return float2(masses.x,(masses.y+.0113f)/(masses.x+.071f));
}
inline float billow(float2 p,float2 a,float2 b,float k,float radius){
    float2 v=b-a;
    float2 q=p-a;
    float t=saturate(dot(v,q)/dot(v,v));
    float2 along=normalize(v);
    float2 trail=q-v*t+4.f*k*t*(1.f-t)*float2(-along.y,along.x);
    return g(length(trail)/radius)*(.31f+.69f*4.f*t*(1.f-t));
}
// Wind shears stretch the high ice cap into narrow, branching ridges.
inline float silverLining(float2 q){
    float l=0;
    if(q.y>-12.47f && q.y<-3.11f){
        l+=0.82f*billow(q,float2(7.08,-4.82),float2(6.77,-5.67),-0.16f,0.042f);
        l+=1.17f*billow(q,float2(5.71,-5.01),float2(5.94,-6.13),0.143f,0.058f);
        l+=0.48f*billow(q,float2(5.89,-6.13),float2(7.12,-6.86),0.11f,0.077f);
        l+=0.43f*billow(q,float2(6.31,-6.54),float2(9.34,-7.17),0.279f,0.11f);
        l+=1.168f*billow(q,float2(10.43,-5.03),float2(11.3,-6.41),0.41f,0.097f);
        l+=0.72f*billow(q,float2(10.21,-5.71),float2(10.71,-6.51),0.15f,0.057f);
        l+=0.766f*billow(q,float2(10.64,-5.85),float2(11.43,-7.37),0.14f,0.31f);
        l+=0.761f*billow(q,float2(11.04,-6.07),float2(10.94,-5.22),-0.28f,0.16f);
        l+=0.41f*billow(q,float2(11.71,-6.51),float2(11.89,-7.37),0.25f,0.36f);
        l+=0.8f*billow(q,float2(12.07,-5.79),float2(13.17,-6.89),0.156f,0.084f);
        l+=0.61f*billow(q,float2(12.51,-6.21),float2(14.19,-6.88),0.162f,0.083f);
        l+=0.29f*billow(q,float2(15.98,-4.55),float2(16.83,-5.67),0.09f,0.451f);
        l+=0.61f*billow(q,float2(22.29,-6.86),float2(25.68,-6.75),-0.25f,0.083f);
        l+=1.04f*billow(q,float2(22.128,-11.761),float2(26.713,-11.441),0.119f,0.198f);
    }
    if(q.y>-6.47f && q.y<0.94f){
        l+=0.94f*billow(q,float2(4.47,-4.35),float2(5.24,-5.5),0.03f,0.231f);
        l+=0.84f*billow(q,float2(4.94,-5.34),float2(5.97,-3.27),-0.17f,0.139f);
        l+=0.63f*billow(q,float2(4.68,-3.04),float2(5.64,-3.55),0.07f,0.099f);
        l+=0.899f*billow(q,float2(5.83,-2.59),float2(6.94,-4.65),-0.34f,0.068f);
        l+=1.52f*billow(q,float2(6.94,-4.54),float2(7.3,-5.32),0.229f,0.055f);
        l+=0.6f*billow(q,float2(6.57,-3.12),float2(6.67,-3.57),0.012f,0.096f);
        l+=0.88f*billow(q,float2(12.24,-3.17),float2(14.13,-3.79),0.132f,0.108f);
        l+=1.16f*billow(q,float2(13.62,-3.53),float2(16.91,-5.83),-0.202f,0.079f);
        l+=0.43f*billow(q,float2(15.18,-3.9),float2(16.84,-4.98),-0.08f,0.198f);
        l+=0.54f*billow(q,float2(17.03,-3.28),float2(16.98,-2.19),-0.15f,0.105f);
        l+=0.649f*billow(q,float2(7.85,-0.85),float2(9.74,-2.57),0.32f,0.125f);
        l+=0.33f*billow(q,float2(8.15,-0.67),float2(10.02,-2.78),-0.27f,0.164f);
        l+=0.756f*billow(q,float2(10.12,-2.26),float2(11.35,-1.46),0.141f,0.142f);
        l+=0.481f*billow(q,float2(11.4,-1.61),float2(10.6,0.149),0.084f,0.168f);
        l+=0.581f*billow(q,float2(2.89,-0.35),float2(6.75,-0.51),-0.31f,0.194f);
        l+=0.566f*billow(q,float2(19.7,-3.29),float2(22.01,-3.618),0.003f,0.129f);
        l+=1.566f*billow(q,float2(24.19,-3.36),float2(28.19,-3.66),-0.034f,0.14f);
        l+=1.37f*billow(q,float2(24.68,-4.09),float2(28.04,-4.73),0.081f,0.087f);
        l+=0.519f*billow(q,float2(23.617,-4.92),float2(25.61,-3.21),-0.18f,0.094f);
        l+=0.819f*billow(q,float2(23.719,-3.241),float2(26.4,-2.61),0.159f,0.094f);
        l+=1.41f*billow(q,float2(23.401,-2.22),float2(27.73,-2.91),0.162f,0.191f);
        l+=0.421f*billow(q,float2(22.338,-1.69),float2(27.67,-2.34),0.34f,0.259f);
    }
    if(q.y>-1.00f && q.y<7.55f){
        l+=0.448f*billow(q,float2(10.91,1.74),float2(11.79,-0.21),0.165f,0.141f);
        l+=0.718f*billow(q,float2(12.84,2.07),float2(14.35,1.32),0.07f,0.078f);
        l+=0.61f*billow(q,float2(14.34,1.55),float2(15.81,0.41),0.072f,0.07f);
        l+=0.971f*billow(q,float2(3.01,0.583),float2(5.71,0.44),-0.138f,0.134f);
        l+=0.651f*billow(q,float2(3.48,4.27),float2(5.49,4.23),0.07f,0.086f);
        l+=0.43f*billow(q,float2(7.842,3.818),float2(10.09,2.21),0.031f,0.159f);
        l+=0.563f*billow(q,float2(19.81,3.12),float2(23.89,5.29),-0.079f,0.176f);
        l+=0.723f*billow(q,float2(21.6,3.99),float2(23.86,3.442),0.091f,0.109f);
        l+=0.53f*billow(q,float2(23.71,3.36),float2(24.79,5.55),-0.238f,0.521f);
    }
    if(q.y>3.48f && q.y<10.89f){
        l+=0.86f*billow(q,float2(4.31,5.396),float2(5.47,5.01),-0.05f,0.049f);
        l+=0.812f*billow(q,float2(6.849,7.95),float2(8.05,5.37),0.323f,0.271f);
        l+=0.731f*billow(q,float2(7.55,5.82),float2(9.59,4.23),0.238f,0.103f);
        l+=0.341f*billow(q,float2(6.71,7.56),float2(6.77,9.44),0.227f,0.218f);
        l+=0.583f*billow(q,float2(11.99,6.87),float2(13.32,6.985),0.08f,0.078f);
        l+=0.86f*billow(q,float2(22.74,4.63),float2(23.24,5.37),0.062f,0.084f);
        l+=0.491f*billow(q,float2(22.43,4.86),float2(23.486,6.824),-0.31f,0.156f);
        l+=0.339f*billow(q,float2(23.99,5.25),float2(25.825,5.34),-0.218f,0.271f);
        l+=0.535f*billow(q,float2(19.84,8.97),float2(23.863,10.25),0.07f,0.124f);
    }
    if(q.y>8.94f && q.y<15.65f){
        l+=1.37f*billow(q,float2(22.051,10.03),float2(29.7,13.07),-0.16f,0.281f);
        l+=1.051f*billow(q,float2(21.7,9.457),float2(28.39,11.99),-0.246f,0.091f);
        l+=0.627f*billow(q,float2(6.19,10.691),float2(9.67,13.73),0.339f,0.46f);
    }
    return l;
}
inline float stormArcs(float2 q){
    float mass=0;
    if(q.y<1.4f){
        mass+=.88f*billow(q,float2(5.48,-3.87),float2(6.49,-6.14),-.42f,.29f);
        mass+=1.07f*billow(q,float2(6.13,-3.19),float2(7.49,-4.91),.39f,.168f);
        mass+=.84f*billow(q,float2(6.1,-5.5),float2(7.72,-6.75),-.326f,.12f);
        mass+=.876f*billow(q,float2(7.01,-3.92),float2(7.76,-6.23),.411f,.16f);
        mass+=1.05f*billow(q,float2(8.61,-1.82),float2(12.95,-5.51),.728f,.17f);
        mass+=1.27f*billow(q,float2(9.63,-4.97),float2(11.3,-7.17),-.31f,.31f);
        mass+=.936f*billow(q,float2(11.28,-5.31),float2(12.27,-6.47),-.21f,.26f);
        mass+=.847f*billow(q,float2(12.47,-5.93),float2(14.94,-7.11),-.336f,.17f);
        mass+=.636f*billow(q,float2(11.3,-1.84),float2(10.98,1.07),-.47f,.41f);
        mass+=.71f*billow(q,float2(8.19,-.87),float2(10.57,-1.51),-.31f,.36f);
        mass+=.63f*billow(q,float2(15.93,-2.09),float2(17.1,-5.68),.71f,.66f);
        mass+=.97f*billow(q,float2(20.13,-11.02),float2(26.4,-13.54),.16f,.32f);
        mass+=.86f*billow(q,float2(22.1,-11.28),float2(26.9,-10.38),-.52f,.24f);
        mass+=.938f*billow(q,float2(24.21,-3.11),float2(28.41,-3.73),-.26f,.124f);
    }
    if(q.y> -2.1f){
        mass+=.61f*billow(q,float2(3.84,.32),float2(8.36,-.42),.58f,.233f);
        mass+=.93f*billow(q,float2(6.03,8.39),float2(8.62,4.11),-.36f,.371f);
        mass+=.886f*billow(q,float2(3.71,13.14),float2(6.17,11.39),.14f,.249f);
        mass+=.639f*billow(q,float2(4.7,9.11),float2(7.7,10.21),-.88f,.36f);
        mass+=.62f*billow(q,float2(8.34,3.64),float2(9.81,1.19),-.18f,.37f);
        mass+=.78f*billow(q,float2(13.7,1.3),float2(16,.061),-.11f,.21f);
        mass+=.877f*billow(q,float2(19.91,10.31),float2(27.48,12.68),-.28f,.281f);
        mass+=1.04f*billow(q,float2(23.81,3.45),float2(21.16,5.03),.08f,.401f);
        mass+=1.02f*billow(q,float2(22.117,4.52),float2(24.54,6.33),.329f,.234f);
        mass+=.74f*billow(q,float2(25.27,4.88),float2(23.85,3.41),.46f,.17f);
        mass+=.751f*billow(q,float2(21.81,14.51),float2(26.7,16.64),.68f,.186f);
        mass+=.572f*billow(q,float2(16.09,12.74),float2(18.94,11.68),-.41f,.54f);
    }
    return mass;
}
kernel void stormVolume(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],constant Frame& f [[buffer(0)]],uint2 id [[thread_position_in_grid]]){
    float2 q=(float2(id)+.5f)/float2(dst.get_width(),dst.get_height())*float2(32,48)-float2(0,24);
    float3 flow=float3(q,24.83);
    float3 eddy=turbulence(vol,flow*.823f);
    float3 fine=turbulence(vol,flow*3.17f+1.09f*eddy);
    float2 p=q+.369f*eddy.xy+.158f*fine.xy;
    float2 mass=iceMass(p);
    float arc=stormArcs(p);
    float cloud=ss(.044f,1.266f,mass.x*.438f+1.016f*arc);
    float h=mix(.163f,mass.y,.746f)+.029f*eddy.z+.013f*fine.z;
    float k=.036f+.044f*cloud+.019f*ss(.77f,2.f,mass.x);
    float dz=stormDepth/dst.get_depth();
    float optical=0.f;
    float3 base=float3(q*float2(3.6f,4.57f),12.45f)+1.23f*fine+.74f*eddy;
    for(int i=int(dst.get_depth())-1;i>=0;--i){
        float level=(float(i)+.5f)*dz;
        float z=(level-h)/k;
        float rho=0.f;
        if(cloud>.001f && abs(z)<1.41f){
            float3 pos=base+float3(stormSun*(level-.161f)*4.9f,z*.79f);
            float shape=fbm(vol,pos,5,.572f);
            float detail=fbm(vol,turn(pos)*3.78f+.43f*eddy,4,.615f);
            float value=.713f*cloud+.17f*arc+shape*.476f+detail*.263f;
            rho=ss(.114f,.729f,value-.516f*z*z)*ss(1.39f,.976f,abs(z));
        }
        float trans=exp(-optical-15.37f*dz*rho);
        dst.write(float4(rho,trans,0,1),uint3(id,i));
        optical+=rho*dz*36.47f;
    }
}
inline float3 polar(float3 p,float3 a);
inline float3 stormCrossing(float3 base,float2 pix,constant Frame& f,Volume vol,Volume veil){
    float t=f.screen.z;
    float4 gl=f.model[20];
    float3 ang=f.model[21].xyz;
    float2 p=(pix-gl.xy-.5f)*float2(1.f,-1.f)/gl.z;
    float r=dot(p,p);
    if(r>1.f || p.x>.497f)return base;
    float3 eye=polar(float3(0,0,gl.w),ang);
    float3 ray=polar(normalize(float3(p,-sqrt(gl.w*gl.w-1.f))),ang);
    float near=-dot(eye,ray);
    float d2=gl.w*gl.w-1.f;
    float bottom=(1.f-r)*d2/(d2+r);
    float R=1.f+stormDepth*.01745329252f;
    float zr=sqrt(max(.000001f,bottom));
    float top=sqrt(bottom+(R-1.f)*(R+1.f));
    float3 foot=eye+ray*(near-zr);
    float3 lid=eye+ray*(near-top);
    float2 a=polarRegion(foot);
    float2 b=polarRegion(lid/R);
    float2 mid=mix(a,b,.43f);
    float strength=ss(64.24f,64.49f,t)*ss(66.294f,65.76f,t)*ss(.998f,.964f,r);
    strength*=ss(-.02f,4.29f,mid.x)*ss(30.58f,27.36f,mid.x)*ss(23.61f,16.79f,abs(mid.y));
    if(strength<=.0001f)return base;
    float2 cloudBase=a+.161f*stormSun;
    float2 cloudTop=b-(stormDepth-.161f)*stormSun;
    float early=ss(65.31f,64.54f,t);
    float late=ss(65.04f,65.91f,t);
    float3 ambient=float3(.028,.077,.113);
    float3 shadow=float3(.029,.071,.119);
    float3 hazeTint=float3(.293,.676,.891);
    float3 pos=float3(mid*.54f,4.18f);
    float drift=fbm(vol,pos+.117f*turbulence(vol,pos*1.41f),5,.554f);
    float sea=ss(5.f,12.f,mid.x)*ss(29.f,25.f,mid.x);
    float glow=g((mid.x-8.21f)*.268f)*g((mid.y+1.56f)*.217f);
    float3 dark=ambient+hazeTint*(.018f*sea+.074f*drift+.066f*glow);
    float aperture=ss(9.16f,19.4f,mid.x);
    float3 light=float3(.448f,.756f,.921f)*(.495f+.043f*late-.084f*aperture);
    float distance=(top-zr)*57.29578f;
    int n=int(clamp(distance*41.f+18.f,31.f,63.f));
    float ds=distance/float(n);
    float path=1.f;
    float3 lit=0;
    for(int i=0;i<n;i++){
        float q=1.f-(float(i)+.5f)/float(n);
        float2 xy=mix(cloudBase,cloudTop,q);
        float3 uv=float3((xy+float2(0,24))/float2(32,48),q);
        float2 sample=veil.sample(linearClamp,uv).rg;
        float tau=1.f-exp(-ds*sample.x*23.4f);
        float plume=sample.y*(.474f+.526f*sample.y);
        float3 layer=shadow+light*(.093f+.326f*plume);
        lit+=layer*path*tau;
        path*=1.f-tau;
        if(path<.017f)break;
    }
    float3 field=dark*path+lit;
    float scud=g((mid.y+.12f)*.96f)*g((mid.x-7.06f)*.143f);
    field+=hazeTint*(.038f+.018f*early+.019f*glow+.064f*scud)*(.917f+.924f*drift);
    float2 crest=mix(a,b,.382f);
    float3 pl=float3(crest,34.41f);
    float3 gust=turbulence(vol,pl*1.13f);
    float3 frost=turbulence(vol,pl*4.37f);
    float3 vane=turbulence(vol,pl*14.83f+.79f*frost);
    float2 warped=crest+.19f*gust.xy+.097f*frost.xy+.051f*vane.xy;
    float caps=silverLining(warped);
    float holes=fbm(vol,pl*4.73f+.82f*frost,5,.661f);
    float curls=fbm(vol,pl*15.51f+1.119f*gust,4,.637f);
    float shelf=ss(.164f,.663f,caps+.029f);
    float frostLight=caps*(.46f+1.23f*holes+.517f*gust.z+.891f*curls);
    float waves=frostLight*(.151f+.046f*early)+.066f*shelf*ss(.18f,.87f,caps+.75f*curls);
    float3 wind=pl*float3(.346f,2.21f,1.f)+.46f*gust;
    float wisp=fbm(vol,wind+2.6f*turbulence(vol,wind*.27f),6,.613f);
    float far=ss(15.f,21.f,mid.x);
    float front=g((mid.y+2.74f)*1.26f)*ss(20.f,27.33f,mid.x);
    // Grazing incidence lights the outboard edges of the low deck.
    float2 windward=warped+.437f*gust.xy+.277f*frost.xy;
    float2 cloudWest=windward-float2(5.02,-2.91);
    float2 cloudMid=windward-float2(10.324,-1.73);
    float2 cloudEast=windward-float2(23.97,4.71);
    float west=g(cloudWest.x*.62f)*g(cloudWest.y*.408f)+.91f*g((windward.x-4.79f)*.339f)*g(windward.y*.86f);
    float east=g((cloudEast.x-.277f*cloudEast.y)*.481f)*g(cloudEast.y*.656f);
    float midShelf=g(cloudMid.x*.627f)*g(cloudMid.y*.29f);
    float swirl=.841f*west+.795f*midShelf+1.14f*east+.681f*g((mid.x-11.38f)*.491f)*g((mid.y+5.4f)*.667f);
    float silver=.94f*swirl*(.791f+.933f*holes+1.37f*wisp);
    float2 delta=mid-float2(14.2,-3.8);
    float glare=g((delta.x+.541f*delta.y)*.36f)*g((delta.y+.62f*delta.x)*.923f);
    float shimmer=ss(64.5f,64.89f,t);
    float thinning=glare*shimmer;
    waves*=1.f-.931f*thinning;
    float band=g((mid.x-5.16f)*.653f);
    float3 frostTint=float3(.354,.717,.84);
    field+=frostTint*(.085f*silver+.042f*band-.019f*far+.031f*thinning+.045f*glow*late);
    field-=hazeTint*ss(11.7f,14.41f,mid.x)*ss(16.93f,15.7f,mid.x)*.019f;
    field+=float3(.75,.876,.98)*front*(.067f+.092f*gust.y+.146f*frost.x+.094f*curls);
    field+=float3(.638,.917,.973)*.192f*g((mid.x-26.75f)*.76f)*g((mid.y-12.18f-.369f*(mid.x-26.75f))*4.68f);
    field+=float3(.636,.801,.917)*(max(0.f,waves)+(.027f+.009f*far)*wisp+.078f*front);
    field-=hazeTint*(.023f+.029f*early)*ss(17.43f,10.821f,mid.x);
    float gleam=g(length(mid-float2(6.53f,5.13f))*16.f)+g(length(mid-float2(6.83f,-.15f))*19.f);
    field+=float3(1,.8,.56)*.56f*gleam;
    float2 bead=mid-float2(22.69,-6.69);
    float2 streak=mid-float2(12.79,6.91);
    field+=float3(1,.786,.614)*(.279f*g(length(bead)*19.43f)+.151f*g(streak.x*4.61f)*g((streak.y-streak.x*.421f)*16.3f));
    return mix(base,field,strength*.952f);
}
