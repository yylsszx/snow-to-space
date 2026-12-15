// Light rakes the curled heads of the cloud rows on the western hemisphere.
// Each row spans two latitude/longitude landmarks, with an angular bow.
inline float bankArc(float2 uv,float x,float y,float ex,float ey,float bow,float width){
    float s=(x-uv.x)/(x-ex);
    if(s<-.1f||s>1.1f)return 0.f;
    float d=uv.y-mix(y,ey,s)-4.f*bow*s*(1.f-s);
    float v=d/width;
    float w=ss(-.1f,.23f,s)*ss(1.1f,.71f,s);
    return (.47f*g(v)+.423f*g(v*3.03f)+.239f*g((v+1.37f)*3.f))*w;
}
inline float streetLight(float2 a){
    float v=0.f;
    if(a.y<-8.f){
        v+=.78f*bankArc(a,65.8f,-28.7f,60.2f,-31.61f,.66f,1.1f);
        v+=.83f*bankArc(a,63.9f,-26.91f,57.5f,-30.82f,-.27f,.93f);
        v+=.99f*bankArc(a,67.2f,-22.1f,54.6f,-28.93f,1.14f,1.06f);
        v+=.64f*bankArc(a,65.6f,-23.8f,56.4f,-26.9f,.41f,.46f);
        v+=1.05f*bankArc(a,62.4f,-21.3f,56.71f,-26.34f,-.52f,.76f);
        v+=.51f*bankArc(a,55.f,-21.f,46.12f,-26.175f,.49f,.57f);
        v+=.87f*bankArc(a,50.f,-25.5f,44.4f,-28.14f,-.45f,.72f);
        v+=.82f*bankArc(a,47.f,-27.4f,40.1f,-31.7f,1.04f,.9f);
        v+=.98f*bankArc(a,67.6f,-18.17f,47.8f,-20.52f,-.54f,.87f);
        v+=.92f*bankArc(a,61.81f,-18.52f,44.f,-21.54f,.42f,1.12f);
        v+=.95f*bankArc(a,55.3f,-20.36f,38.9f,-21.88f,.47f,.52f);
        v+=1.1f*bankArc(a,67.62f,-14.75f,60.4f,-17.74f,.48f,.61f);
        v+=.71f*bankArc(a,66.79f,-14.35f,61.14f,-15.17f,-.23f,.41f);
        v+=.81f*bankArc(a,62.7f,-10.97f,52.7f,-14.88f,-.42f,.68f);
        v+=.57f*bankArc(a,58.27f,-11.44f,50.82f,-12.87f,-.18f,.37f);
        v+=.83f*bankArc(a,54.f,-12.91f,45.2f,-13.98f,-.21f,.68f);
        v+=1.f*bankArc(a,50.25f,-12.36f,41.97f,-15.81f,.39f,.65f);
        v+=1.09f*bankArc(a,74.21f,-21.09f,66.31f,-22.94f,.04f,.28f);
        v+=1.36f*bankArc(a,75.09f,-11.57f,67.08f,-12.92f,.27f,.31f);
        v+=.63f*bankArc(a,73.91f,-11.85f,65.74f,-10.26f,-.64f,.52f);
    }
    if(a.y>-18.f && a.y<12.f){
        v+=1.37f*bankArc(a,65.98f,-11.53f,57.f,-12.08f,.83f,.87f);
        v+=1.31f*bankArc(a,69.f,-9.23f,61.54f,-9.62f,.44f,.49f);
        v+=1.12f*bankArc(a,67.12f,-8.51f,59.3f,-8.6f,-.55f,.41f);
        v+=.81f*bankArc(a,65.9f,-8.1f,55.87f,-6.9f,-.22f,.69f);
        v+=.93f*bankArc(a,60.8f,-8.13f,48.63f,-8.3f,.21f,.34f);
        v+=.81f*bankArc(a,52.3f,-9.f,39.3f,-13.3f,.51f,.53f);
        v+=.98f*bankArc(a,58.77f,-7.74f,44.1f,-8.25f,.62f,.74f);
        v+=.87f*bankArc(a,66.14f,-4.55f,61.2f,-4.72f,.21f,.62f);
        v+=1.02f*bankArc(a,58.18f,-4.72f,51.37f,-5.18f,-.37f,.48f);
        v+=1.14f*bankArc(a,56.73f,-3.6f,48.36f,-3.33f,.45f,.86f);
        v+=.88f*bankArc(a,57.2f,-2.89f,49.f,-2.54f,.07f,.31f);
        v+=.78f*bankArc(a,57.2f,-2.75f,50.f,-1.14f,-.26f,.39f);
        v+=1.06f*bankArc(a,54.2f,-4.91f,43.2f,-5.7f,.24f,.48f);
        v+=.71f*bankArc(a,51.5f,-5.87f,40.2f,-6.5f,-.29f,.42f);
        v+=.46f*bankArc(a,69.8f,-3.68f,64.14f,-3.24f,.21f,.93f);
        v+=.95f*bankArc(a,71.42f,-3.04f,63.2f,-2.64f,.04f,.29f);
        v+=.66f*bankArc(a,69.f,-1.68f,59.7f,-1.14f,-.45f,.29f);
        v+=.91f*bankArc(a,62.f,-.12f,48.5f,1.65f,-.46f,.58f);
        v+=.71f*bankArc(a,60.f,.98f,52.17f,2.31f,.51f,.61f);
        v+=.86f*bankArc(a,54.6f,1.23f,45.17f,.83f,.47f,.93f);
        v+=1.27f*bankArc(a,47.6f,-1.1f,35.82f,-2.8f,.42f,.63f);
        v+=1.19f*bankArc(a,70.92f,3.08f,66.61f,6.12f,-.39f,.8f);
        v+=.68f*bankArc(a,65.77f,3.59f,61.6f,4.61f,.3f,.81f);
        v+=.97f*bankArc(a,58.18f,3.53f,50.8f,2.68f,.37f,.71f);
        v+=.68f*bankArc(a,53.21f,2.24f,46.23f,4.92f,-.41f,.64f);
        v+=1.09f*bankArc(a,67.63f,6.42f,50.93f,9.51f,.94f,.46f);
        v+=1.11f*bankArc(a,67.29f,7.81f,60.47f,8.43f,.02f,.84f);
        v+=.74f*bankArc(a,57.13f,7.3f,48.99f,9.43f,-.31f,.59f);
    }
    if(a.y>5.f){
        v+=1.35f*bankArc(a,76.15f,9.52f,65.4f,12.56f,.25f,.34f);
        v+=.72f*bankArc(a,71.98f,14.61f,66.84f,15.19f,.018f,.17f);
        v+=1.12f*bankArc(a,67.8f,10.64f,55.88f,14.72f,-.45f,.66f);
        v+=.77f*bankArc(a,61.8f,11.43f,51.67f,12.83f,-.49f,.55f);
        v+=.93f*bankArc(a,55.08f,8.03f,41.2f,7.98f,.77f,.62f);
        v+=1.06f*bankArc(a,57.4f,10.8f,46.8f,15.78f,-.67f,.54f);
        v+=1.31f*bankArc(a,64.93f,16.19f,59.6f,18.33f,-.37f,.87f);
        v+=1.11f*bankArc(a,66.18f,18.87f,59.36f,22.19f,-.2f,.87f);
        v+=1.12f*bankArc(a,66.01f,21.52f,59.34f,27.63f,-1.41f,.76f);
        v+=.77f*bankArc(a,66.17f,24.27f,57.88f,27.82f,-.1f,.59f);
        v+=.81f*bankArc(a,56.79f,15.28f,48.41f,18.3f,-.64f,.61f);
        v+=1.02f*bankArc(a,58.03f,21.1f,45.31f,23.26f,.68f,.67f);
        v+=.78f*bankArc(a,53.2f,25.51f,48.61f,31.59f,-.47f,.79f);
    }
    return v;
}

// A thin veil of condensation covers the source and the lower jet together.
// The azimuthal unit vector wraps around the pole without a longitude seam.
// Short-range scattering above ten arc-shaped clusters in each of three
// polar bands. The interstices and the two central rings remain dark.
inline float3 clusterHalos(float theta,float phi,float3 n,float t,Volume vol){
    float sweep=ss(65.03f,65.53f,t)*(1.f-.412f*ss(68.21f,69.16f,t));
    if(sweep<.0001f)return 0;
    float front=ss(66.14f,67.398f,t);
    float distant=ss(67.47f,68.19f,t);
    float early=ss(66.32f,65.61f,t);
    float az=phi*.0174532925f;
    float west=ss(.841f,-.5f,cos(az));
    float island=seam((phi-21.35f)/36.f);
    float band=g(pow(island/.397f,2.f));
    float sector=ss(.428f,.22f,island);
    float3 flux=float3(.54,.839,.968);
    float2 b=n.xy*87.f;
    float3 jitter=turbulence(vol,float3(b,.12f));
    float noise=fbm(vol,float3(b*1.713f,7.8f)+.89f*jitter,4,.634f);
    float lens=theta+.31f*jitter.x+.12f*noise;
    float first=g((lens-9.53f)*.496f);
    float middle=g((lens-15.71f)*.481f);
    float outer=g((lens-21.26f)*.653f);
    float beam=.853f*first+1.18f*middle+.887f*outer;
    float cloud=(.67f*band+.33f*sector)*beam*(.976f+.346f*noise+.284f*jitter.y);
    float gap=ss(5.43f,7.91f,theta)*ss(23.6f,21.87f,theta);
    float light=cloud*(.091f+.091f*front-.074f*ss(68.43f,69.26f,t))-gap*(.055f+.023f*front-.041f*ss(68.41f,69.26f,t));
    light+=.044f*g((theta-6.401f)*.826f)*west;
    light-=.04f*g(theta*.204f)+.034f*gap*ss(65.78f,66.121f,t)*ss(68.12f,67.42f,t);
    light+=.04f*distant*gap+.033f*ss(68.24f,67.57f,t)+.011f*front;
    light+=early*(.136f*west-.053f)*ss(24.89f,13.f,theta);
    float perimeter=ss(18.5f,24.78f,theta)*ss(30.13f,26.47f,theta);
    light+=perimeter*(.102f*front+.043f-.093f*west-.108f*early);
    return flux*light*sweep*ss(31.f,29.57f,theta);
}
inline float3 ionVeil(constant Frame &f, Volume vol,float2 pix,float3 color,float3 original,float3 a,float3 b,float3 d){
    float t=f.screen.z;
    float sweep=ss(64.f,64.253f,t)*ss(68.83f,68.12f,t);
    float4 gl=mix(f.globe,f.model[26],sweep);
    float3 axis=mix(polarTurn(f),f.model[27].xyz,sweep);
    float2 xy=(pix-gl.xy)/gl.z*float2(1,-1);
    float r2=dot(xy,xy);
    if (r2>=1.f)return color;
    float k=gl.w*gl.w-1.f;
    float z=k/(gl.w+sqrt(1.f-r2));
    float3 n=polar(normalize(float3(xy*z*rsqrt(k),gl.w-z)),axis);
    float angle=acos(clamp(n.z,-1.f,1.f))*57.29578f;
    float veil=ss(64.09f,64.46f,t)*ss(68.66f,66.85f,t)*ss(86.f,76.87f,angle)*ss(1.f,.945f,r2);
    if(angle<31.f && t>65.03f)color+=clusterHalos(angle,atan2(n.y,n.x)*57.29578f,n,t,vol);
    if(veil<.0002f)return color;
    float polarFog=ss(65.06f,65.71f,t)*ss(68.57f,67.61f,t);
    float inner=ss(32.f,25.6f,angle);
    float direct=ss(65.14f,65.59f,t)*ss(67.41f,66.21f,t);
    float3 polarLight=float3(.619,.79,.929)*(.043f*direct-.018f*polarFog*ss(14.f,23.f,angle));
    polarLight+=float3(.419,.621,.768)*(.081f*ss(65.49f,65.09f,t)-.027f*ss(66.26f,67.04f,t));
    polarLight+=.244f*polarFog*clamp(original-a,-.148f,.256f);
    if(angle<22.f){
        return color+veil*polarLight;
    }
    float3 eddy=turbulence(vol,n*17.f+23.f);
    float3 p=float3(normalize(n.xy)*71.f,angle*.872f);
    p+=eddy*.84f+turbulence(vol,p*1.152f)*.21f;
    p.z+=.019f*(t-65.f);
    float swell=fbm(vol,p*float3(.59f,.59f,1.f),4,.6f);
    float3 w=p*float3(4.31f,4.31f,1.02f);
    float fibres=fbm(vol,w,4,.633f);
    float crests=fbm(vol,w*2.28f,3,.54f);
    float height=.69f*swell+.659f*fibres+.31f*crests;
    float rim=g((height-.146f)*11.f);
    float body=ss(-.128f,.27f,height);
    float cover=ss(-.171f,.22f,swell+.44f*fibres);
    float magnify=ss(66.81f,64.89f,t);
    float near=ss(65.36f,64.68f,t);
    float3 spill=mix(a,b,.421f);
    float3 pulse=clamp(original-spill,-.204f,.474f);
    float3 gas=float3(.588,.789,.985)*(.5f+.83f*d.g);
    float light=.69f*height+.266f*(rim-.205f)+.37f*(body-.379f);
    float3 plate=gas*light*(.052f+.083f*magnify);
    plate-=pulse*(.068f+.77f*cover)*(.58f+.42f*magnify);
    float peak=ss(.563f,1.037f,color.g);
    plate-=float3(.72,.98,.97)*peak*(.057f+.113f*near)*(.451f+.77f*body);
    plate+=gas*((.057f*near+.013f)*ss(.753f,.31f,color.g)+.018f*ss(65.8f,66.96f,t));
    float field=ss(68.53f,65.37f,angle);
    float phi=atan2(-n.y,-n.x)*57.29578f;
    float mouth=ss(65.31f,64.57f,t);
    float streak=ss(64.42f,64.82f,t)*ss(67.5f,66.13f,t);
    float tilt=ss(67.36f,65.83f,t);
    float boundary=ss(70.3f,66.3f,angle)*ss(55.f,64.2f,angle);
    float scale=ss(38.f,27.f,abs(phi))*ss(29.f,43.f,angle)*ss(83.f,73.2f,angle);
    plate*=.21f+.6f*field;
    if(scale>.0001f){
        float2 warp=float2(angle,phi)+.49f*eddy.xy+.179f*turbulence(vol,p*2.13f).xy;
        float stitch=fbm(vol,p*float3(13.4f,13.4f,4.17f),4,.6f);
        warp.y+=.17f*fibres+.078f*stitch;
        float street=streetLight(warp);
        float grey=saturate(street*(.741f+.61f*swell+.52f*fibres+.65f*stitch));
        float flash=g((grey-.39f)*6.31f)*.161f;
        float3 frost=mix(float3(.463,.687,.811),float3(.691,.827,.939),field);
        float ash=(grey+.37f*grey*stitch+flash)*(.099f+.089f*tilt);
        float shade=.033f*field+.011f*(1.f-field);
        float slit=g((angle-58.76f)*.281f)*(g((phi+4.15f)*.55f)+g((phi-14.35f)*.346f));
        slit+=.931f*g((angle-51.38f)*.261f)*g((phi+.871f)*.712f);
        slit+=.761f*g((angle-57.37f)*.2f)*g((phi+12.4f)*.32f);
        slit+=.847f*g((angle-65.49f)*.212f)*g((phi-14.04f)*.589f);
        slit+=.68f*g((angle-60.2f)*.21f)*g((phi-.44f)*.571f);
        plate+=scale*frost*(ash-shade*tilt-.047f*slit)*(1.08f-.34f*mouth)*(.591f+.409f*tilt);
        plate+=scale*(float3(.018,.042,.045)*ss(68.7f,72.f,angle)-float3(.017,.034,.041)*boundary)*tilt;
        plate+=scale*float3(.614,.771,.884)*(1.f-field)*(.031f+.174f*stitch)*max(0.f,.26f+swell+.71f*crests);
    }
    plate-=float3(.004,.013,.019)*field*ss(64.4f,64.69f,t)*ss(66.77f,66.23f,t);
    float tip=ss(.599f,.851f,color.g);
    plate+=field*tip*(float3(.067,-.016,-.034)*ss(65.f,66.61f,t)-float3(.031,.042,.041)*mouth);
    plate+=field*pulse*(.154f+.061f*streak);
    plate+=field*float3(.781f,.961f,1.f)*(.119f+.024f*ss(66.07f,66.94f,t))*clamp(original-a,-.24f,.47f);
    float inspect=ss(64.22f,64.59f,t)*ss(69.134f,68.256f,t);
    float3 scatter=float3(.477,.784,.953)*(.119f-.062f*ss(65.16f,66.85f,t));
    plate+=scatter*inspect*field*(.277f+1.071f*b.g)*(.932f+.211f*height);
    float base=ss(64.26f,64.58f,t)*ss(65.35f,64.82f,t);
    plate+=float3(.013,.039,.052)*base*ss(.6f,.21f,color.g);
    plate+=float3(.03,.001f,-.015)*tip+.009f*tip*tilt;
    float3 frost=float3(.611,.792,.92);
    float edge=ss(48.f,55.f,angle)*ss(79.f,73.f,angle);
    float wind=ss(64.26f,64.61f,t)*ss(67.32f,66.44f,t);
    float shade=ss(65.041f,65.56f,t)*ss(68.2f,67.53f,t);
    float bend=g((angle-46.41f)/3.59f);
    plate+=frost*(.026f*bend*shade-.041f*edge*wind+.018f*g((angle-60.f)/3.11f)*mouth);
    plate+=frost*(.033f*mouth*ss(44.f,33.f,angle)-.021f*g((angle-36.f)*.16f)*shade);
    float breakup=ss(64.59f,65.39f,t)*ss(67.63f,66.78f,t);
    plate-=float3(.017,.031,.037)*edge*breakup*ss(.47f,.86f,color.g);
    plate+=.017f*frost*ss(64.957f,64.45f,t);
    plate+=.093f*clamp(original-a,-.111f,.147f)*ss(65.64f,64.99f,t);
    float latitude=ss(65.31f,66.02f,t)*ss(68.531f,67.82f,t);
    float count=ss(24.21f,33.49f,angle)*ss(68.29f,64.07f,angle)*latitude;
    plate-=gas*count*light*(.04f+.074f*magnify);
    plate+=count*(.002f*gas-.134f*clamp(original-a,-.17f,.65f));
    float sheet=ss(65.02f,65.63f,t)*ss(66.89f,66.18f,t);
    float west=ss(.18f,-.51f,xy.x);
    plate+=float3(.57f,.864f,.963f)*sheet*ss(68.91f,65.23f,angle)*(.051f*west+.046f*g((angle-38.f)*.161f));
    float farSide=ss(66.19f,66.817f,t)*ss(67.9f,67.34f,t);
    plate-=frost*farSide*ss(29.f,41.f,angle)*ss(68.83f,63.27f,angle)*west*.032f;
    plate+=frost*farSide*.024f*g((angle-65.7f)*1.35f);
    float folded=ss(65.32f,70.31f,angle)*ss(64.24f,64.53f,t)*ss(66.43f,65.74f,t);
    return color+mix(plate,polarLight,inner)*veil*(1.f-.677f*folded);
}
