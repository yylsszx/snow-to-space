// Low Antarctic cloud streets. Coordinates are in the same reference frame
// as the surveyed excavation. The middle deck crosses the western ice divide.
inline float ovalBank(float2 p,float2 center,float2 radius){
    float2 v=(p-center)/radius;
    return exp(-dot(v,v));
}
inline float2 lowFronts(float2 p,Volume vol){
    float x=p.x,y=p.y;
    float r=length(p);
    float3 n=turbulence(vol,float3(p*.00131f,21.3f));
    float2 q=p+122.f*n.xy+68.f*turbulence(vol,float3(p*.0034f,6.31f)).xy;
    float2 v=q+174.f*n.yz;
    float sw=0,ne=0,se=0,nw=0;
#define PUFF(x,y,a,b) ovalBank(q,float2(x,y),float2(a,b))
#define BANK(x,y,a,b) ovalBank(v,float2(x,y),float2(a,b))
    if(r<2410.f){
        // Two broken streamers rising over the foreground lip.
        sw=max(PUFF(-1103,-727,147,148),PUFF(-952,-889,142,162));
        sw=max(sw,PUFF(-1383,-1019,289,114));
        sw=max(sw,PUFF(-829,-1166,171,253));
        sw=max(sw,PUFF(-666,-1032,248,111));
        sw=max(sw,PUFF(-457,-1340,163,397));
        sw=max(sw,PUFF(-1293,-1366,248,217));
        sw+=.427f*PUFF(-1036,-1146,476,283);
        sw=max(sw,PUFF(-321,-1176,68,135)*.593f);
        se=max(PUFF(763,-526,204,116),PUFF(903,-624,114,148));
        se=max(se,.75f*PUFF(493,-648,142,103));
        se=max(se,PUFF(656,-426,102,94)*.711f);
        se=max(se,.67f*PUFF(441,-1121,81,77));
        ne=max(PUFF(803,861,261,294),.727f*PUFF(562,1069,186,254));
        ne=max(ne,PUFF(1119,1384,272,251));
        ne=max(ne,PUFF(242,1254,111,194)*.736f);
        ne+=.43f*PUFF(954,1187,446,327);
        nw=max(PUFF(-1008,880,131,332),.613f*PUFF(-824,1301,174,127));
        nw=max(nw,PUFF(-1215,1313,193,179));
        nw=max(nw,.871f*PUFF(-1680,1417,274,328));
        nw=max(nw,.62f*PUFF(-559,1146,74,185));
    }
    float near=max(max(sw,se),max(nw,ne))*ss(2384.f,1716.f,r);
    float main=0.f;
    if(x>1285.f && x<5100.f){
        float east=PUFF(1554,-32,204,217);
        east=max(east,PUFF(1822,109,249,172));
        east=max(east,PUFF(2178,7,213,177));
        east=max(east,.828f*PUFF(2135,504,187,171));
        east=max(east,.727f*PUFF(1752,588,101,166));
        east=max(east,.831f*PUFF(1743,-572,276,126));
        east+=.361f*PUFF(1829,-4,597,287);
        east=max(east,BANK(2633,16,571,308)+.321f*BANK(2112,94,613,302));
        east=max(east,BANK(2493,-786,538,481));
        east=max(east,BANK(2472,-1521,441,401));
        east=max(east,BANK(3348,175,691,252));
        east=max(east,.837f*BANK(3245,-796,671,207));
        east=max(east,.616f*BANK(3546,-1199,516,291));
        east=max(east,BANK(1963,-1271,178,433));
        east+=.266f*BANK(2461,-393,565,1023);
        main=max(main,east*ss(1286.f,1508.f,x)*ss(4924.f,4031.f,x));
    }
    if(x< -1309.f && x> -6418.f){
        float west=BANK(-2506,-38,269,728);
        west=max(west,BANK(-2529,664,498,136));
        west=max(west,.852f*BANK(-2386,871,302,287));
        west=max(west,BANK(-2721,-878,333,371));
        west=max(west,BANK(-3094,338,331,256));
        west=max(west,BANK(-3323,-527,264,618));
        west=max(west,BANK(-3664,-1118,613,359));
        west=max(west,BANK(-4088,21,461,358));
        west=max(west,BANK(-3628,-284,471,463));
        west=max(west,.792f*BANK(-3328,-1784,441,801));
        west=max(west,.976f*BANK(-2707,-1618,257,272));
        west=max(west,.917f*BANK(-2177,-1297,204,174));
        west=max(west,.763f*BANK(-1827,-1012,138,97));
        west=max(west,.836f*BANK(-4659,391,194,278));
        west=max(west,BANK(-5237,-1448,771,508));
        west=max(west,.894f*BANK(-5692,-832,429,347));
        west+=.339f*BANK(-3044,-231,758,1134);
        main=max(main,west*ss(-1363.f,-1794.f,x)*ss(-6418.f,-5758.f,x));
    }
    float random=fbm(vol,float3(v*.00069f,19.464f)+n*.28f,6,.541f);
    float north=ss(1051.f,2324.f,v.y)*ss(3927.f,1662.f,abs(v.x+1210.f));
    north+=.847f*BANK(-1698,1817,535,648)+.371f*BANK(-616,1893,913,701);
    north+=.726f*BANK(-2501,2111,543,613)+.924f*BANK(-3666,2491,1617,531);
    north+=.433f*BANK(-4004,1982,974,497);
    north+=.96f*BANK(1938,2182,712,693)+.81f*BANK(3181,2346,927,457);
    north+=.71f*BANK(4904,2357,1181,382)+.344f*BANK(5963,3173,712,557);
    north-=.611f*BANK(86,1212,277,413);
    north-=.614f*BANK(-1146,2294,353,449);
    north-=.677f*BANK(388,2404,442,409);
    north=clamp(north,0.f,1.16f);
    main=max(main,north);
    float south=.921f*BANK(-564,-3002,518,296)+.451f*BANK(-1411,-2708,832,429);
    south+=.931f*BANK(-1727,-1847,462,271);
    south+=.497f*BANK(-18,-3411,311,516)+.984f*BANK(965,-3061,236,681);
    south+=.86f*BANK(2116,-2711,334,672)+.824f*BANK(3711,-2096,374,473);
    south+=.75f*BANK(1302,-2217,384,361)+.488f*BANK(-2353,-3181,546,517);
    south+=.86f*BANK(2661,-3578,637,497)+.894f*BANK(4059,-753,426,247);
    south+=.923f*BANK(5106,36,311,581)+.971f*BANK(5578,-1134,631,308);
    south+=.46f*BANK(4981,-1847,379,358)+.648f*BANK(-4618,-3282,621,291);
    main=max(main,south);
    float overall=max(.0f,.48f+.83f*random+.62f*n.x-.21f*ss(3114.f,5402.f,-y));
    main=max(main,overall*ss(3519.f,4663.f,r));
    main*=ss(6991.f,5723.f,abs(x))*ss(1073.f,1479.f,r);
    main+=ss(.023f,.741f,main)*(.807f*random+.439f*n.y+.096f);
    float height=373.f+32.f*n.x+21.f*random+29.f*ss(1389.f,3197.f,x);
    height-=39.f*g((x+953.f)/531.f)*ss(1534.f,379.f,r);
    float3 eddy=turbulence(vol,float3(p*.00354f,13.51f));
    float2 m=lowCloudCell(p+106.f*n.xy+51.f*eddy.xy);
    float blend=ss(.003f,.435f,m.x);
    float manual=max(near,main);
    float street=ss(1842.f,2668.f,r);
    float floor=(.217f-.068f*street)*manual;
    float crest=ss(1288.f,1824.f,x)*ss(2426.f,1723.f,x)*ss(-183.f,-604.f,y);
    float west=ss(-1731.f,-2147.f,x)*ss(-2727.f,-2268.f,x)*ss(811.f,-37.f,y);
    float breakups=fbm(vol,float3(p*.00194f,16.4f)+.27f*n,4,.594f);
    float shadow=ss(.016f,.432f,breakups+.32f*n.z-.166f*random);
    float mass=max(max(.754f*near,.481f*main),(.614f+.114f*street)*m.x+floor);
    float3 skew=float3(rot(p,-.74f)*float2(.0016f,.00276f),7.314f);
    float thermals=fbm(vol,skew+.51f*n,5,.591f);
    float piling=.27f*thermals-.12f*eddy.z-.41f*n.y;
    mass+=piling*ss(.08f,.54f,mass);
    mass*=1.013f-.387f*crest-.273f*west-.327f*shadow;
    mass+=.17f*near*ss(1389.f,891.f,r);
    mass+=.135f*sw*ss(1582.f,871.f,r);
    mass*=1.f-.176f*ss(1490.f,3861.f,x)*g((y+1486.f)/1031.f);
    mass+=.071f*g((x+2601.f)/1346.f)*g((y-847.f)/558.f);
    mass*=1.f-.341f*g((x+1627.f)/313.f)*g((y+1364.f)/773.f);
    float shelf=ss(3053.f,4151.f,p.x)*ss(-884.f,-1860.f,p.y)*ss(7114.f,6268.f,p.x);
    shelf*=ss(-4683.f,-4091.f,p.y);
    float face=.061f+.823f*ss(6340.f,5418.f,p.x)*g((y+3211.f)/381.f);
    mass*=1.f-shelf*(1.f-face*.856f);
    float westLead=ss(-5132.f,-7593.f,p.x)*ss(5583.f,2491.f,p.y);
    mass*=1.f-.775f*westLead;
    mass*=1.f-.203f*ss(2639.f,4488.f,r)*ss(-1199.f,-4391.f,p.y);
    float spurs=ss(3356.f,4577.f,p.x)*ss(6678.f,6133.f,p.x)*ss(228.f,-1295.f,p.y);
    mass*=1.f-.483f*spurs*ss(-3291.f,-2993.f,p.y);
    mass+=.169f*BANK(4101,-1002,722,321)+.277f*BANK(5400,-3062,300,384);
    mass+=.211f*BANK(2623,-2936,333,554)+.198f*BANK(3713,-2124,361,872);
    mass+=.21f*BANK(1373,-2866,251,398);
    float swGap=ss(-1769.f,-2554.f,p.x)*ss(-5476.f,-4081.f,p.x)*ss(-2371.f,-1212.f,p.y)*ss(1484.f,104.f,p.y);
    mass+=swGap*(.278f+.261f*n.x+.12f*thermals);
    mass+=.249f*BANK(1963,-671,302,191)+.283f*BANK(901,-1021,246,186);
    mass*=1.f-.36f*ss(-2592.f,-4376.f,x)*ss(311.f,2061.f,y);
    mass*=1.f-.24f*g((x+291.f)/422.f)*ss(1382.f,1973.f,y);
    float ceiling=mix(height,m.y,blend*.874f);
    return float2(saturate(mass),ceiling);
#undef BANK
#undef PUFF
}
inline float2 highFronts(float2 p,Volume vol){
    float3 p0=float3(p*.00014f,6.19f);
    float3 n=turbulence(vol,p0*2.291f);
    float2 u=p+861.f*n.xy;
    float breakUp=fbm(vol,p0*1.93f+n*.19f,5,.541f);
    float left=ss(-4786.f,-7044.f,u.x)*ss(-3169.f,-1440.f,u.y+.343f*(u.x+7804.f));
    float right=ss(5093.f,7742.f,u.x)*ss(-2903.f,-1176.f,u.y);
    float edge=ss(3074.f,5312.f,-u.y)*ss(2468.f,5832.f,abs(u.x+1310.f));
    float cap=ss(6412.f,10311.f,u.y);
    float cover=max(max(left,right),max(edge,cap));
    float field=.648f+.86f*breakUp+.376f*n.z;
    field-=.534f*g((u.x+6221.f)/2562.f)*g((u.y-1958.f)/1396.f);
    field-=.631f*g((u.x-5811.f)/1756.f)*g((u.y-2486.f)/1311.f);
    float2 cell=highCloudCell(p+83.f*n.xy);
    float variation=saturate(field*cover);
    float mass=max(.59f*variation,cell.x+.208f*variation);
    float westGap=ss(-3916.f,-6341.f,p.x)*ss(-12727.f,-8649.f,p.x)*ss(6771.f,3611.f,p.y);
    float southGap=ss(3309.f,5241.f,p.x)*ss(8914.f,6413.f,p.x)*ss(711.f,-319.f,p.y)*ss(-5899.f,-3501.f,p.y);
    float shape=.722f*ss(.123f,.573f,cell.x)+.291f*ss(-.11f,.39f,breakUp);
    mass*=1.f-.962f*max(westGap,southGap)*(1.f-shape);
    mass*=.883f+.117f*ss(.241f,.577f,breakUp);
    float ceiling=mix(1124.f+128.f*n.y+.017f*p.y,cell.y,ss(.011f,.381f,cell.x));
    return float2(saturate(mass),max(880.f,ceiling));
}
inline float condensation(float3 p,float2 a,bool high,Volume vol){
    if(a.x<.043f)return 0.f;
    float r=length(p.xy);
    float fine=ss(1531.f,4859.f,r);
    float2 lateral=rot(p.xy,.615f);
    float3 uvw=float3(lateral,p.z)*float3(.00376f,.00222f,.00463f)+float3(12.71f,13.317f,6.18f);
    if(high)uvw=uvw*.385f+float3(6.74f,31,17);
    float3 curl=turbulence(vol,uvw*.897f);
    float3 v=uvw+.433f*curl+.247f*turbulence(vol,uvw*2.73f+31.67f);
    float bend=(p.z-a.y)/(high?204.f:89.f+31.f*fine);
    float f=fbm(vol,v*1.71f,4,.581f);
    float puffs=fbm(vol,v*.783f+float3(.64,7.23,26.7),4,.508f);
    float vert=g(bend-.92f*puffs-.31f*curl.x);
    float billows=0;
    float amp=.551f;
    float3 w=4.28f*v+.26f*curl+float3(2.41f,.91f,18.63f);
    for(int i=0;i<4;i++){
        float4 s=random4(vol,w);
        float lobe=.46f-abs((s.x-.497f)*1.81f+.543f*(s.y-.52f));
        billows+=amp*(lobe-.143f);
        amp*=.557f;
        w=turn(w)*2.123f+.34f*s.yzw+25.1f;
    }
    float scale=.863f+.223f*fine;
    float shape=a.x*vert+scale*(.778f*f+1.021f*puffs+1.047f*billows+.228f*curl.y);
    float density=ss(.055f,.571f,a.x)*ss(.479f,.891f,shape)*ss(.082f,.508f,vert);
    return density*(.417f+.61f*a.x)*ss(294.f,476.f,r);
}
// Broken low scud crossing the lip of the excavation. Its clustered
// lobes have a lower base and a softer rise than the tall cloud streets.
inline float snowScud(float3 p,Volume vol){
    if(p.z<158.f || p.z>533.f || p.y> -147.f || p.y< -2118.f || abs(p.x)>2123.f)return 0.f;
    float3 w=float3(p.xy/228.f,p.z/172.f);
    float3 heave=turbulence(vol,w*.76f);
    float3 curl=turbulence(vol,w*1.74f+heave*.36f);
    float3 q=p+heave*float3(69,102,67)+curl*float3(52,42,41);
    float4 grain=random4(vol,w*2.14f+curl*.27f+heave*.32f);
    float cell=fbm(vol,w*1.19f+curl*.38f+heave*.31f,5,.589f);
    float vapor=fbm(vol,w*4.11f+heave*.67f+curl*.453f,4,.519f);
    float core=0,crest=0;
#define SCUD(a,b,c,x,y,z) {float3 u=(q-float3(a,b,c))/float3(x,y,z);float d=exp(-dot(u,u));core=max(core,d);crest+=d;}
    if(p.x<0.f){
        SCUD(-1101,-719,357,112,137,77)
        SCUD(-976,-841,341,139,166,95)
        SCUD(-881,-914,326,156,139,97)
        SCUD(-1084,-1103,343,242,178,132)
        SCUD(-1277,-991,337,156,99,94)
        SCUD(-1422,-1007,323,113,83,66)
        SCUD(-1441,-1228,318,282,218,117)
        SCUD(-1273,-1321,339,139,219,84)
        SCUD(-1034,-1325,333,154,171,119)
        SCUD(-848,-1077,358,231,163,136)
        SCUD(-842,-1271,357,151,139,147)
        SCUD(-612,-1014,359,243,127,117)
        SCUD(-467,-1116,365,108,129,101)
        SCUD(-694,-1162,314,113,106,111)
        SCUD(-453,-1362,343,121,226,92)
        SCUD(-467,-1537,316,151,224,76)
    }else{
        SCUD(412,-643,373,114,108,72)
        SCUD(543,-589,378,102,94,63)
        SCUD(683,-516,354,199,96,81)
        SCUD(752,-604,341,136,103,106)
        SCUD(860,-708,322,114,108,74)
        SCUD(972,-443,303,139,82,83)
        SCUD(1546,-116,428,183,307,164)
        SCUD(1729,-163,412,276,171,123)
    }
#undef SCUD
    float pad=.663f*core+.427f*min(1.f,crest*.524f);
    float perturb=.592f*cell+.437f*vapor+.171f*(grain.r-.49f);
    float density=ss(.221f,.649f,pad+perturb)*ss(.063f,.379f,pad);
    float margin=ss(-161.f,-394.f,p.y)*ss(163.f,278.f,p.z)*ss(531.f,414.f,p.z);
    return density*margin*(p.x<0.f?.79f:.399f)*ss(-1874.f,-1284.f,p.y);
}
// Layers are parameterised by distance along the sun direction. All samples
// in one column can share a single pass integrating optical thickness.
constant float2 raySlope=float2(-1.063f,.287f);
inline float2 lightChart(float3 p){return p.xy-raySlope*(p.z-396.f);}
inline float3 lightPoint(float2 q,float h){
    float z=(h+deckSlope*(q.y-raySlope.y*396.f))/(1.f-deckSlope*raySlope.y);
    return float3(q+raySlope*(z-396.f),z);
}
inline float cloudLevel(float k){return 63.f+9.f*k+20.f*max(0.f,k-72.f);}
inline float levelIndex(float h){return h<=711.f?(h-63.f)/9.f:72.f+(h-711.f)/29.f;}
inline float2 cloudXY(float2 p){
    float2 d=max(0.f,abs(p)-3500.f);
    return .5f+sign(p)*(min(abs(p),3500.f)+2.f*d/(1.f+sqrt(1.f+.00628f*d)))/14600.f;
}
inline float3 cloudUVW(float3 p){
    return float3(cloudXY(lightChart(p)),(clamp(levelIndex(p.z-deckSlope*p.y),0.f,104.f)+.5f)/105.f);
}
kernel void anvil(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],uint2 id [[thread_position_in_grid]]){
    float2 q=((float2(id)+.5f)/float(dst.get_width())-.5f)*14600.f;
    float2 far=max(0.f,abs(q)-3500.f);
    q+=sign(q)*far*far*.00157f;
    float2 a=lowFronts(lightPoint(q,202.f).xy,vol);
    float2 b=lowFronts(lightPoint(q,376.f).xy,vol);
    float2 c=lowFronts(lightPoint(q,544.f).xy,vol);
    float2 pos=lightPoint(q,1131.f).xy;
    float zhigh=1276.f+.018f*pos.y-2.669e-6f*sq(pos.x)-1.251e-6f*sq(pos.y);
    float2 top=highFronts(lightPoint(q,max(880.f,zhigh)).xy,vol);
    float depth=0.f;
    for(int i=104;i>=0;i--){
        float h=cloudLevel(float(i));
        float3 p=lightPoint(q,h);
        bool high=i>72;
        float2 layer=high?top:h<376.f?mix(a,b,ss(202.f,376.f,h)):mix(b,c,ss(376.f,544.f,h));
        float density=0;
        if(abs(h-layer.y)<(high?433.f:219.f)&&layer.x>.028f){
            density=condensation(float3(p.xy,h),layer,high,vol);
            density*=high?ss(1637.f,1403.f,h)*ss(734.f,889.f,h):ss(705.f,561.f,h)*ss(74.f,167.f,h);
        }
        if(!high)density=max(density,snowScud(p,vol));
        float amount=density*(high?.681f:.286f);
        float pass=exp(-depth-.51f*amount);
        dst.write(float4(density,pass,0,1),uint3(id,i));
        depth+=amount;
    }
}
inline float3 crossCloud(float3 color,ViewRay r,float hit,float2 pix,constant Frame& f,Volume vol,Volume clouds,Volume stratusVol){
    float t=f.screen.z;
    float z=r.o.z;
    float2 u=pix/float2(960.f,504.f);
    float trans=1.f;
    float3 vapor=0;
    float margin=ss(46.7f,48.3f,t);
    float2 drift=float2(-1.31f,.41f)*(t-50.2f);
    float slopeZ=max(.126f,-r.d.z+deckSlope*r.d.y);
    float eyeHeight=r.o.z-deckSlope*r.o.y;
    float3 origin=r.o+float3(drift,0);
    float start=max(0.f,(eyeHeight-1640.f)/slopeZ);
    if(t>46.69f){
        float seed=hash(floor(pix*f.screen.xy/float2(960.f,504.f)));
        int bands=t<50.31f?1:2;
        for(int band=bands-1;band>=0;band--){
            bool high=band>0;
            float highZ=min(eyeHeight,high?1625.f:634.f);
            float lowZ=max(eyeHeight-slopeZ*hit,high?747.f:111.f);
            if(highZ<=lowZ)continue;
            int steps=high?(f.screen.w>6?32:22):(f.screen.w>6?51:36);
            float stepSize=(highZ-lowZ)/(slopeZ*float(steps));
            float begin=(eyeHeight-highZ)/slopeZ;
            float3 first=origin+r.d*begin;
            float3 last=origin+r.d*(begin+stepSize*float(steps));
            if(high&&max(length(first.xy),length(last.xy))<4076.f)continue;
            for(int k=0;k<steps;k++){
                float3 p=first+r.d*(stepSize*(float(k)+.281f+.438f*seed));
                float3 uvw=cloudUVW(p);
                float2 bulk=clouds.sample(linearClamp,uvw).xy;
                if(bulk.x<.006f)continue;
                float radius=length(p.xy);
                float density=bulk.x;
                float fresh=ss(668.f,1841.f,radius);
                density*=high?.571f:.436f+.548f*fresh;
                density*=1.f-.326f*g((p.x-1966.f)/812.f)*g((p.y+298.f)/1187.f);
                density*=1.f-.193f*ss(1273.f,2473.f,-p.x)*g((p.y+268.f)/937.f);
                float bright=bulk.y;
                float3 light=mix(float3(.204,.262,.311),float3(.89,.899,.897),bright);
                light+=.026f*(density-.47f)+.009f*ss(-111.f,1721.f,p.y);
                light-=.019f*ss(5294.f,2787.f,radius);
                light+=.045f*g((p.x-1727.f)/893.f)*g((p.y+389.f)/978.f);
                light+=.043f*g((p.x+1884.f)/971.f)*g((p.y-612.f)/937.f);
                light+=.082f*ss(3817.f,6701.f,radius);
                light+=.014f*ss(-27.f,-2963.f,p.y);
                light-=.018f*ss(-1916.f,-3891.f,p.x);
                light-=.033f*g((p.x+1072.f)/862.f)*g((p.y+976.f)/706.f);
                light-=.061f*ss(1277.f,224.f,radius);
                float hand=ss(-292.f,-818.f,p.y)*ss(-1861.f,-1214.f,p.y)*ss(2171.f,1211.f,radius);
                float eastLow=g((p.x-793.f)/311.f)*g((p.y+564.f)/176.f);
                float3 diffuse=mix(float3(.278,.339,.371),float3(.827,.834,.837),bright);
                light=mix(light,diffuse,saturate(.829f*hand+.732f*eastLow));
                density*=1.f+.163f*hand-.053f*eastLow;
                density*=1.f-.617f*g((p.x-498.f)/231.f)*g((p.y+635.f)/218.f);
                float lowSouth=ss(-1514.f,-2618.f,p.x)*ss(-4082.f,-3319.f,p.x)*ss(-1593.f,-1178.f,p.y)*ss(1112.f,139.f,p.y);
                light+=.091f*lowSouth;
                light-=.064f*ss(-2704.f,-4278.f,p.x)*ss(124.f,1466.f,p.y);
                light+=.049f*g((p.x-2361.f)/814.f)*g((p.y+316.f)/718.f);
                float width=high?.00689f:.0253f;
                float a=1.f-exp(-density*stepSize*width);
                vapor+=light*(a*trans);
                trans*=1.f-a;
                if(trans<.008f)break;
            }
        }
    }
    float3 alt=mix(float3(.377,.43,.47),float3(.586,.627,.632),ss(51.f,54.f,t));
    float haze=ss(50.54f,54.36f,t)*.271f;
    float3 at=r.o+r.d*hit;
    float r2=length(at.xy);
    float groundRadius=length((r.o+r.d*min(hit,z/(-r.d.z))).xy);
    float groundVisible=ss(1048.f,1910.f,groundRadius);
    float clear=ss(1146.f,652.f,groundRadius)*ss(49.5f,52.17f,t);
    float3 scud=float3(at.xy*.000391f,14.1f);
    float3 distort=turbulence(vol,scud);
    float crack=fbm(vol,scud+.24f*distort,8,.529f)-.12f;
    float fissure=-.273f*g(crack/.0082f)+.23f*g((crack-.016f)/.0115f);
    float shadow=ss(-.3f,.314f,crack+.42f*distort.y);
    float3 sheet=float3(.234,.293,.331)+.147f*shadow+.073f*distort.x+fissure;
    float blendSnow=ss(2021.f,4761.f,groundRadius+712.f*distort.y);
    color=mix(color,sheet,blendSnow*(.144f+.817f*ss(10411.f,14238.f,groundRadius)));
    float3 iceArea=float3(at.xy*.000273f+distort.xy*.09f,7.004f);
    float hairline=fbm(vol,iceArea*.81f+.051f*turbulence(vol,iceArea*4.3f),7,.511f);
    float split=ss(3729.f,5461.f,groundRadius)*ss(481.f,232.f,at.z);
    float relief=ss(-.371f,.13f,distort.x+.573f*distort.y)*.974f;
    float gapLine=hairline+.017f*distort.y-.063f;
    float seam=-.314f*g((gapLine-.0069f)/.0064f)+.213f*g((gapLine+.0071f)/.0068f);
    color+=.31f*split*relief*(seam+.068f*hairline);
    if(groundRadius>2217.f&&t>49.87f){
        float2 fault=faultFloor(at.xy,vol);
        color+=(-.42f*fault.x+.478f*fault.y)*ss(2217.f,2696.f,groundRadius)*ss(49.87f,50.48f,t);
    }
    color+=float3(.015,.024,.025)*ss(50.f,51.8f,t)*groundVisible;
    float3 blue=float3(.271,.33,.367);
    color=mix(color,blue,ss(49.1f,51.01f,t)*ss(1620.f,5300.f,r2)*.251f);
    if(groundRadius>864.f && trans>.014f && t>46.69f){
        float3 p=at+float3(drift,0);
        float direct=clouds.sample(linearClamp,cloudUVW(p)).g;
        color=mix(color,float3(.109,.174,.218),groundVisible*.264f*margin*(1.f-direct));
    }
    color=mix(color,alt,haze*(.12f+.88f*groundVisible));
    color=mix(color,color*trans+vapor,margin);
    color=mix(color,float3(.834,.838,.842),ss(51.88f,54.f,t)*.269f*(1.f-.67f*clear));
    float3 hazeCoord=(r.o+r.d*start)*.00154f;
    float cloudVeil=fbm(vol,hazeCoord+31.5f,5);
    color=mix(color,alt+.06f*cloudVeil,.105f*ss(49.f,53.f,t)*(1.f-.82f*clear));
    float3 q=(r.o+r.d*max(0.f,(z-2382.f)/(-r.d.z)))*.00139f;
    q.xy=rot(q.xy,-.58f)*float2(.71f,1.55f);
    q+=turbulence(vol,q*1.23f)*.34f;
    float veil=fbm(vol,q,6,.612f);
    color=mix(color,float3(.834,.851,.849)+veil*.081f,
        .132f*ss(-.01f,.543f,veil)*ss(50.57f,53.11f,t)*ss(54.19f,52.79f,t)*(1.f-.92f*clear));
    color*=1.f-.196f*ss(49.4f,51.18f,t)*ss(53.38f,52.09f,t)*ss(1258.f,636.f,groundRadius)*trans;
    color+=float3(.064f,.062f,.053f)*ss(50.75f,51.62f,t)*ss(53.1f,52.17f,t)*ss(571.f,1632.f,groundRadius);
    float fall=ss(49.27f,50.51f,t)*ss(53.12f,52.14f,t);
    color-=fall*(.051f*g((u.x-.153f)/.245f)*ss(50.21f,49.86f,t)+.012f)*ss(785.f,1421.f,groundRadius);
    color=mix(color,float3(.405f,.458f,.489f),ss(50.04f,51.42f,t)*ss(53.61f,52.81f,t)*.129f);
    float flare=ss(51.88f,53.42f,t)*g((u.x-.825f+.59f*(t-53.f)+.41f*(u.y-.55f))/.309f);
    color+=float3(.273,.16,.15)*flare*ss(54.3f,53.16f,t);
    float bounce=ss(50.91f,53.14f,t)*ss(54.6f,53.32f,t);
    color+=float3(.092,.057,.039)*bounce*(.26f+g((u.x+.53f*(u.y-.5f)-.117f)*4.f));
    color+=float3(.088,.108,.101)*ss(50.14f,51.27f,t)*ss(53.69f,53.04f,t)*ss(.681f,.992f,u.x);
    float gap=g((u.x-.766f+.236f*(t-53.6f))/.192f)*g((u.y-.403f)/.318f)*ss(53.02f,53.56f,t);
    color*=1.f-.389f*gap;
    color*=1.f-.101f*bounce*ss(.61f,.97f,u.x);
    color+=float3(.059,.06,.042)*g((t-53.42f)/.665f)*ss(.548f,.118f,u.x);
    color+=float3(.061,.07,.048)*g((t-53.14f)/.564f)*g((u.y-.956f)/.195f)*g((u.x-.563f)/.293f);
    float snowfield=ss(50.13f,51.61f,t)*ss(53.76f,53.29f,t)*ss(710.f,1376.f,groundRadius);
    color-=float3(.015,.016,.017)*snowfield;
    color-=.005f*ss(49.97f,50.32f,t)*ss(51.15f,50.73f,t)*ss(.311f,.034f,u.x);
    color-=float3(.029,.018,.011)*snowfield*g((t-52.67f)/.773f)*ss(.071f,.61f,u.x);
    color+=.014f*ss(51.1f,51.84f,t)*ss(53.64f,53.49f,t)*ss(1322.f,526.f,groundRadius);
    color+=float3(.014,.003,.001)*g((t-52.42f)/.741f);
    color+=float3(.037,.033,.024)*ss(48.7f,49.72f,t)*ss(52.39f,50.91f,t)*ss(642.f,1267.f,groundRadius);
    color+=float3(.028,.017,.014)*g((t-52.91f)/.476f)*ss(1161.f,4077.f,groundRadius);
    float side=ss(51.02f,52.67f,t)*ss(53.64f,53.21f,t);
    color+=.046f*side*ss(.43f,.029f,u.x);
    color-=.047f*ss(50.12f,51.09f,t)*ss(52.31f,51.31f,t)*ss(.42f,.87f,u.x);
    color-=.037f*ss(49.64f,51.03f,t)*ss(52.94f,52.31f,t)*ss(1591.f,598.f,groundRadius);
    float rim=ss(49.1f,49.81f,t)*ss(50.84f,50.29f,t);
    color+=.063f*rim*ss(.689f,.918f,u.x)*ss(.57f,.174f,u.y);
    float lowIce=ss(46.41f,47.47f,t)*ss(49.66f,48.74f,t);
    color+=lowIce*(.013f*ss(901.f,1154.f,groundRadius)+.022f*ss(.692f,.964f,u.x));
    color-=float3(.026,.013,.012)*g((t-52.48f)/.44f)*ss(.09f,.416f,u.x);
    color+=.026f*ss(50.24f,51.42f,t)*ss(52.68f,52.03f,t)*g((u.x-.239f)/.29f);
    color+=.044f*ss(51.61f,52.16f,t)*ss(53.77f,53.38f,t)*ss(.654f,.938f,u.x)*ss(.051f,.333f,u.y);
    // The same break in the high cloud also reveals the ice shelf on
    // the sphere. Its windward edge curves under the shaft of light.
    float loft=ss(52.84f,53.287f,t)*ss(54.12f,53.71f,t);
    float2 skyNormal=float2(sin(f.orbit.y),cos(f.orbit.y));
    float2 uv=(pix-float2(0,f.orbit.x))/f.orbit.z-skyNormal;
    float2 coast=orbitalNormal(uv,f.model[39]).xy*1000.f;
    float2 q2=coast+float2(.211f*veil,.076f*cloudVeil);
    float stripe=q2.x-.18f*(q2.y+14.11f);
    float ocean=g((stripe+1.51f)/.79f)*g((q2.y+14.136f)/.943f);
    float streak=g((stripe+2.96f)/.38f)*g((q2.y+14.02f)/1.91f);
    float deck=ss(-14.7f,-13.1f,q2.y);
    float flares=ss(.03f,.396f,veil+.73f*cloudVeil);
    float flareLine=ss(52.86f,53.57f,t)*ss(54.14f,53.77f,t);
    float right=ss(.54f,.874f,u.x);
    color=mix(color,float3(.137,.256,.304)+.136f*veil+.103f*cloudVeil,
              loft*ss(.03f,.822f,ocean)*(.56f-.18f*flares));
    color+=float3(.093,.074,.068)*loft*streak;
    color+=.101f*loft*right*g((q2.x+.554f)/.741f);
    color+=flareLine*right*(.072f+.084f*deck+.051f*flares);
    color-=.086f*loft*ss(.34f,.151f,u.x)*ss(.21f,.69f,u.y);
    color+=float3(.074,.071,.06)*loft*g((u.x-.212f)/.189f)*ss(.456f,.127f,u.y);
    color-=float3(.054,.049,.044)*g((t-53.332f)/.44f)*ss(.1f,.309f,u.x);
    color-=.043f*g((t-52.72f)/.297f)*ss(.087f,.316f,u.x)*ss(.88f,.472f,u.x);
    color+=.034f*g((t-53.18f)/.46f)*ss(.774f,.928f,u.x)*ss(.367f,.749f,u.y);
    float sunset=g((t-53.258f)/.46f);
    color+=float3(.072,.041,.047)*sunset*g((u.x+.221f*(u.y-.39f)+.341f*(t-53.f)-.809f)/.163f);
    color-=.144f*sunset*ss(.776f,.921f,u.x)*ss(.637f,.229f,u.y);
    color+=.073f*ss(.37f,.874f,u.y)*ss(.14f,.41f,u.x)*g((t-53.46f)/.289f);
    color-=.037f*g((t-53.181f)/.46f)*ss(.187f,.321f,u.x)*ss(.65f,.459f,u.x);
    color+=.042f*g((t-52.96f)/.277f)*g((u.x-.483f)/.119f);
    color+=.082f*g((t-53.3f)/.368f)*g((u.x-.912f)/.096f)*g((u.y-.5f)/.196f);
    color+=.028f*g((t-53.449f)/.449f)*g((u.x-.317f)/.228f)*ss(.19f,.557f,u.y);
    float reveal=ss(48.29f,49.47f,t)*ss(51.08f,50.12f,t);
    float west=ss(-1162.f,-1654.f,at.x)*g((at.x+1816.f)/441.f);
    color-=reveal*west*.072f*ss(.443f,.74f,color.g);
    color+=reveal*west*.071f*ss(.492f,.295f,color.g);
    float cape=ss(49.16f,49.68f,t)*ss(50.86f,50.19f,t);
    color+=cape*.089f*g((at.x-1668.f)/352.f)*g((at.y+83.f)/216.f);
    color+=.065f*g((t-51.68f)/.455f)*ss(.244f,.041f,u.x);
    color+=.063f*g((t-52.52f)/.598f)*ss(.387f,.049f,u.y);
    float overhead=ss(49.87f,51.15f,t)*ss(53.25f,52.28f,t);
    float ridgeLight=ss(1468.f,2718.f,at.x)*ss(-5091.f,-2870.f,at.y);
    color+=float3(.025,.021,.023)*overhead*ridgeLight*ss(52.41f,51.64f,t-ss(.689f,.94f,u.y)*.26f);
    float3 white=float3(.079,.083,.079);
    color+=white*overhead*g((at.x+1813.f)/589.f)*g((at.y+783.f)/857.f);
    color+=white*overhead*ss(-1366.f,-2146.f,at.y)*g((at.x-961.f)/1681.f)*.699f;
    color+=white*overhead*ss(.39f,.089f,u.y)*g((u.x-.341f)/.101f)*.611f;
    color-=float3(.011,.017,.009)*overhead*g((at.x+2754.f)/916.f);
    color-=float3(.044,.048,.053)*overhead*g((at.x+1057.f)/429.f)*ss(.37f,.71f,u.y);
    color+=.081f*ss(51.24f,51.93f,t)*ss(53.6f,53.19f,t)*ss(.742f,.989f,u.x)*ss(.43f,.03f,u.y);
    color+=float3(.054,.049,.043)*g((t-53.038f)/.238f)*ss(.93f,.17f,u.x+.06f-.56f*u.y);
    color+=float3(.073,.063,.059)*overhead*g((at.x-4891.f)/806.f)*ss(-374.f,-2115.f,at.y)*g((t-51.795f)/.38f);
    color+=.084f*ss(51.8f,52.31f,t)*ss(53.33f,53.12f,t)*g((u.x-.491f)/.102f)*ss(.575f,.921f,u.y);
    float westBank=ss(50.14f,50.72f,t)*ss(52.47f,51.89f,t);
    float westCrag=ss(-795.f,-1581.f,at.x)*ss(-1657.f,-1300.f,at.y)*ss(517.f,-41.f,at.y);
    color-=float3(.096,.091,.086)*westBank*westCrag;
    color-=float3(.083,.087,.082)*g((t-51.21f)/.391f)*ss(.783f,.99f,u.x)*ss(.779f,.52f,u.y);
    color+=float3(.066,.075,.079)*g((t-50.803f)/.443f)*ss(.217f,.014f,u.x)*ss(.179f,.693f,u.y);
    color+=float3(.046,.039,.038)*g((t-51.953f)/.397f)*g((u.x-.269f)/.107f)*g((u.y-.641f)/.148f);
    color-=float3(.063,.054,.037)*g((t-52.366f)/.481f)*g((u.x-.197f)/.111f)*ss(.53f,.06f,u.y);
    color+=.014f*g((t-51.436f)/.474f);
    float above=ss(50.12f,50.73f,t)*ss(52.67f,52.08f,t);
    float bankWest=g((at.x+3398.f)/722.f)*g((at.y+383.f)/1292.f);
    color+=.062f*above*bankWest;
    color+=float3(.091,.073,.069)*ss(50.24f,51.05f,t)*ss(52.39f,51.87f,t)*ss(.718f,.986f,u.x)*ss(.21f,.662f,u.y);
    color+=.052f*above*g((u.x-.718f)/.12f)*g((u.y-.459f)/.146f);
    color-=.034f*above*ss(.407f,.114f,u.x)*ss(.655f,.941f,u.y);
    color-=.042f*above*g((u.x-.342f)/.104f)*ss(.701f,.435f,u.y)*ss(.129f,.347f,u.y);
    color+=.031f*ss(50.62f,51.29f,t)*ss(53.4f,53.07f,t)*ss(1011.f,569.f,groundRadius);
    color+=float3(.154,.155,.149)*ss(51.64f,52.42f,t)*ss(53.59f,53.11f,t)*g((u.x-.501f)/.132f)*ss(.768f,.98f,u.y);
    if(t>52.56f){
        float3 beyond=daylight(pix,f,vol,stars(pix,t,vol),stratusVol,stratusVol);
        float entry=ss(52.993f,53.273f,t)*ss(53.771f,53.574f,t);
        float rightBank=ss(.554f,.714f,u.x)*ss(.61f,.817f,u.y);
        color=mix(color,float3(.214,.271,.316)+.157f*cloudVeil,.654f*entry*rightBank*ss(.96f,.72f,u.x));
        color+=.057f*entry*g((u.x-.72f+.48f*(t-53.379f)+.413f*(u.y-.334f))/.082f);
        color-=.058f*entry*ss(.41f,.583f,u.x)*ss(.757f,.61f,u.x);
        color+=.119f*entry*ss(.391f,.033f,u.x)*ss(.477f,.956f,u.y);
        float blend=ss(52.95f,54.23f,t);
        blend+=.29f*ss(53.19f,53.63f,t)*(1.f-blend);
        blend*=1.f-.17f*clear*ss(53.6f,53.37f,t);
        color=mix(color,beyond,ss(.0f,1.f,blend+cloudVeil*blend*(1.f-blend)*1.22f));
    }
    return color;
}
