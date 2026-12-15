// Haul roads. xy are the across and along coordinates, z the half width.
inline float3 lanes(float2 world,float2 p){
    float3 track=float3(163.f,p.x,7.f);
    for(int i=0;i<8;i++){
        Haul a=roads[i];
        float d=world.y-roadY(a,world.x)-(i==4?bendLane(world.x):0.f);
        if(abs(d/a.unit)<abs(track.x))track=float3(d/a.unit,p.x,a.width/a.unit);
    }
    if(world.y< -1544.f){
        float2 v=p-float2(-36,-1389);
        track=float3(length(v*float2(1,.96))-142.f,atan2(v.x,v.y)*142.f,10.8f);
        if(p.y< -1528.f)track=float3(p.x+142.f+sin((p.y+1600)*.013f)*47.f,p.y,6.7f);
    }
    return track;
}
// Layers broken away from the bank by the northward cut. A sloping
// snow shelf grades to a nearly vertical scarp along the exposed edge.
inline float bench(float2 p,float x,float y,float top,float w,float d,float inclination,float rough){
    float2 v=p-float2(x,y);
    float u=v.y+inclination*v.x+rough+2.41f*sin(x+.33f*v.x)+1.28f*sin(.83f*v.x+.624f*v.y);
    float rim=abs(v.x-.24f*v.y+rough*.71f)-w;
    float slope=top+.119f*v.x+.126f*u+rough*.586f-.077f*abs(v.x);
    return slope-max(.011f,max(rim*.781f,max((u-d)*.796f,(-d-u)*1.09f)));
}
inline float spoil(float2 world,Volume vol){
    if(world.y> -773.f||world.y< -1731.f||abs(world.x)>487.f||length(world)<1000.f)return 0;
    float4 local=works(world);
    float2 p=local.xy;
    float3 road=lanes(world,p);
    float d=abs(road.x)-road.z;
    float n=fbm(vol,float3(p*.084,5),6,.521f);
    float broad=fbm(vol,float3(p.x*.013,p.y*.024,11),5,.583f);
    float small=max(.1f,.32f+.54f*broad+n);
    float h=(2.03f+1.6f*broad)*small*g((d-3.66f)/3.53f);
    float rows=1.41f*g((p.y+1288.f+.116f*p.x+6.6f*broad)/10.17f)*g((p.x+41.f)/54.f);
    rows+=.82f*g((p.y+1291.f+.131f*p.x)/6.81f)*g((p.x-3.f)/129.f);
    rows+=.918f*g((p.y+1167.f+.018f*p.x)/5.3f)*g((p.x+7.f)/185.f);
    rows+=.69f*g((p.y+1367.f+.076f*p.x+sin(.048f*p.x)*4)/9.68f)*g((p.x+21.f)/212.f);
    rows+=.43f*g((p.y+1356.f+.112f*p.x+6.3f*broad)/28.77f);
    rows+=.83f*g((p.y+1422.f+.079f*p.x+6.3f*broad)/19.57f);
    rows+=2.64f*g((p.y+1567.f-.04f*p.x)/37.f)*g((p.x-69.f)/170.f);
    rows+=.88f*g((p.y+1058.f-.051f*p.x+4.7f*n)/9.1f)*g((p.x+94.f)/65.f);
    rows+=2.8f*ss(311.f,481.f,abs(p.x))+.95f*ss(-1510.f,-1640.f,p.y);
    h+=(7.8f+8.f*broad+5.8f*n)*rows;
    h+=max(.01f,(.143f+broad+n*.46f)*1.8f);
    // Snow cap above the bucket wheel. The crest dips to the left of the conveyor.
    float crest=g((p.y+1558.f-.115f*p.x)/42.f);
    float cap=ss(-63.f,39.f,p.x)*ss(198.f,126.f,p.x);
    float seamIce=p.y-.339f*p.x+5.7f*n+2.6f*broad;
    float ribs=fbm(vol,float3(p.x*.028f,seamIce*.118f,42.f),6,.58f);
    float shale=(24.4f-.084f*abs(p.x-49.f)+5.76f*fbm(vol,float3(p*.062f,77),5)+3.1f*n+5.84f*ribs)*crest;
    shale+=7.26f*g((seamIce+1597.f)/18.3f)*g((p.x-28.f)/51.f);
    h=mix(h,max(shale,1.f+h*.62f),cap*ss(-1481.f,-1536.f,p.y));
    h+=g((p.y+1561.f)/42.f)*g((p.x+143.f)/74.f)*9.11f;
    h+=ss(-1541.f,-1601.f,p.y)*g((p.x+179.f)/49.f)*(18.3f+4.52f*broad+11.35f*ribs);
    if(p.y< -1480.f&&p.y> -1696.f&&p.x<177.f&&p.x> -174.f){
        float ub=n+.42f*ribs;
        float tilt=fbm(vol,float3(p*.19f,19),5,.614f);
        float scab=fbm(vol,float3(p*.56f,4),4,.65f);
        float fault=5.17f*ub+.881f*tilt+.269f*scab;
        float b=bench(p,-22,-1623,16.f,12.41f,7.76f,-.473f,fault);
        b=max(b,bench(p,1.3f,-1613,16.4f,16,11.4f,-.328f,fault));
        b=max(b,bench(p,26,-1606,18.73f,21.37f,16.4f,.327f,fault));
        b=max(b,bench(p,72,-1598,20.31f,23,17.3f,.116f,fault));
        b=max(b,bench(p,55,-1571,28.34f,20.1f,12.3f,.236f,fault));
        b=max(b,bench(p,36,-1553,29.35f,13.17f,10.7f,-.061f,3.54f*ub));
        b=max(b,bench(p,74,-1551,25.34f,13.7f,11.67f,.33f,fault));
        b=max(b,bench(p,104,-1563,26.7f,20.f,13.41f,.414f,fault));
        b=max(b,bench(p,-137,-1578,16.4f,21.71f,11.1f,.037f,fault));
        b=max(b,bench(p,-117,-1573,14.9f,9.31f,12.1f,.413f,fault));
        float shear=ss(-1603.f,-1617.f,p.y)*ss(-38.f,-21.f,p.x);
        float lid=ss(-1499.f,-1547.f,p.y)*ss(-1.f,23.f,p.x);
        float splinter=ss(-1549.f,-1581.f,p.y)*ss(0.f,-36.f,p.x);
        h=mix(h,max(.74f*h,b+.67f*scab+1.11f*tilt),max(.46f*splinter,max(shear,lid)*.621f));
    }
    // The bucket and two crawler tracks clear a crescent through the bank.
    float rake=ss(-99.f,-61.f,p.x)*ss(48.f,4.f,p.x)*ss(-1475.f,-1531.f,p.y)*ss(-1627.f,-1583.f,p.y);
    h*=1.f-.676f*rake;
    float inset=ss(-1626.f,-1704.f,world.y);
    float wear=ss(-.73f,2.04f,d);
    h=max(0.f,h*wear)*ss(-997.f,-1012.f,world.y)*ss(483.f,260.f,abs(world.x));
    float carved=local.w*h*(1.f-inset);
    float padA=ss(-1594.f,-1582.f,world.y)*ss(-1552.f,-1566.f,world.y)*ss(29.f,51.f,world.x)*ss(98.f,75.f,world.x);
    float padB=ss(-1447.f,-1438.f,world.y)*ss(-1412.f,-1426.f,world.y)*ss(68.f,82.f,world.x)*ss(135.f,119.f,world.x);
    carved*=1.f-.971f*max(padA,padB);
    float cutWheel=ss(-1652.f,-1623.f,world.y)*ss(-1586.f,-1598.f,world.y)*ss(9.f,24.f,world.x)*ss(65.f,48.f,world.x);
    carved*=1.f-.789f*cutWheel;
    float west=ss(21.f,2.f,world.x)*ss(-31.f,-6.f,world.x)*g((world.y+1624.f-.37f*world.x)/18.6f);
    carved+=west*max(0.f,1.21f+4.11f*broad+2.1f*n+2.97f*ribs);
    if(world.y> -1348.f){
        float r=length(world);
        float cut=apronMask(world);
        float ridge=fbm(vol,float3(world*float2(.091,.127),31),6,.66);
        float drift=fbm(vol,float3(world*float2(.061,.38),55),4,.56);
        float spoil=.17f+.31f*ridge+.21f*drift;
        float backbone=g((world.y+1232.1f-.05f*world.x+1.82f*ridge)/5.81f);
        spoil+=max(.04f,2.7f+2.96f*ridge+drift)*backbone*ss(128.f,-15.f,world.x);
        spoil+=.46f*ss(1191.f,1280.f,r)*(.4f+ridge);
        carved=mix(carved,max(.0f,spoil)*cut*ss(1008.f,1021.f,r),ss(-1348.f,-1297.f,world.y));
    }
    if(world.y> -1332.f && world.y< -1223.f){
        float spine=fbm(vol,float3(world*float2(.077f,.21f),24.71f),5,.611f);
        float salt=fbm(vol,float3(world*.471f,9.81f),4,.57f);
        float d=world.y-roadY(roads[4],world.x)-bendLane(world.x);
        float cleared=ss(8.f,12.81f,abs(d));
        float left=ss(13.f,-7.f,world.x)*ss(-103.f,-71.f,world.x);
        float lower=g((d+13.63f+1.63f*spine)/6.3f);
        float ribs=ss(-.16f,.413f,salt+.72f*spine+.71f*n);
        float west=left*lower*max(.13f,1.14f+2.73f*n+1.77f*spine+1.71f*ribs);
        float east=ss(76.f,172.f,world.x)*ss(325.f,231.f,world.x)*g((d-13.7f+2.31f*spine)/9.f);
        float ice=east*max(.19f,4.86f+3.73f*spine+2.8f*n+1.92f*ribs);
        carved=carved*mix(.011f,1.f,cleared)+cleared*(west+ice+(.41f+.61f*spine+.32f*salt)*lower);
    }
    return local.z+carved;
}
inline float siteHeight(Image field,float2 p){
    return field.sample(linearClamp,(p-float2(0,-1255))/1024.f+.5f).g;
}
inline void edgeRelief(ViewRay r,Image field,thread float &hit){
    if(r.o.y> -856.f||r.o.z<1.f||r.d.z>-.031f||r.d.y<.1f)return;
    float last=max(0.f,max((r.o.z-195.f)/(-r.d.z),(-1721.f-r.o.y)/r.d.y));
    float limit=min(hit,(-817.f-r.o.y)/r.d.y);
    float d=last;
    for(int i=0;i<145;i++){
        if(d>=limit)break;
        float3 p=r.o+r.d*d;
        float diff=p.z-siteHeight(field,p.xy);
        if(length_squared(p.xy)<999970.f)break;
        if(diff<.005f){
            for(int j=0;j<7;j++){
                float m=(last+d)*.5f;
                float3 a=r.o+r.d*m;
                if(a.z>siteHeight(field,a.xy))last=m;else d=m;
            }
            hit=d;
            break;
        }
        last=d;
        d+=max(.311f,diff*.541f)/(.56f-r.d.z);
    }
}
inline float3 site(float3 world,float t,Volume vol,Image field){
    float3 p=workDust(world);
    float r=length(p.xy);
    float3 road=lanes(world.xy,p.xy);
    float2 xy=world.xy;
    float z=p.z;
    float2 normal=float2(siteHeight(field,xy-float2(.29,0))-siteHeight(field,xy+float2(.29,0)),siteHeight(field,xy-float2(0,.29))-siteHeight(field,xy+float2(0,.29)));
    float3 n=normalize(float3(normal,.58f));
    float3 broad=float3(p.xy*.023f,55);
    float ridge=fbm(vol,broad,4);
    float dirt=fbm(vol,p*.13f+31.4f,7,.62f);
    float gravel=fbm(vol,p*.93f,4,.63f);
    float age=fbm(vol,float3(p.x*.006f,p.y*.011f,27),4,.63f);
    float light=ss(-.04f,.74f,age+.091f*ridge+.0023f*(p.x-27.f));
    float slope=ss(-.15f,.81f,n.z-n.x*.6f);
    float bed=.232f+.131f*ridge+.1f*age+.054f*dirt+.036f*gravel;
    float rock=ss(1.13f,5.24f,z-2.46f*ridge-1.6f*gravel)*ss(.99f,.347f,n.z-.18f*dirt);
    float snow=ss(.011f,.489f,dirt+.73f*ridge+.56f*age+.061f*gravel);
    float drift=ss(1165.f,1117.f,r)*.076f+.103f*g((p.y+1190.f)/29.f);
    bed+=(.139f+.112f*light)*snow+.088f*light+drift;
    bed*=.59f+.41f*slope;
    bed=mix(bed,.117f+.041f*gravel+.105f*slope,rock*.91f);
    float lane=road.x+.187f*ridge+.089f*dirt;
    float dist=abs(lane)-road.z;
    float track=ss(3.41f,-1.53f,dist+2.66f*gravel+1.95f*dirt);
    track*=.677f+.22f*ss(-.09f,.29f,ridge);
    float verge=g((dist-2.58f-1.29f*dirt)/2.6f);
    bed+=verge*(.062f+.133f*dirt+.094f*gravel);
    float stripes=fbm(vol,float3(lane*2.f,road.y*.049f,2),5,.65f);
    float wheel=seam((lane+.102f*stripes)/5.2f);
    float grit=vn(float2(lane*3.5f,road.y*.358f));
    float tarmac=.164f+stripes*.087f+.048f*gravel+.051f*dirt+.036f*age+.022f*grit;
    tarmac+=.092f*g((wheel-.263f)/.042f)+.067f*ss(.872f,.99f,grit);
    tarmac*=1.f-.12f*ss(.064f,.181f,wheel)*ss(.5f,.33f,wheel);
    tarmac+=.089f*g(dist/.28f)+.089f*light;
    bed=mix(bed,tarmac,track);
    if(r<1010.f){
        bed=.213f+.043f*dirt+.028f*gravel;
        if(r<1001.38f||abs(r-1008.1f)<.51f)bed+=.21f;
        if(seam((p.x+p.y)/14.f)<.021f)bed*=.62f;
    }
    float broadShadow=.35f*g((p.x+69.f)/91.f)*g((p.y+1478.f)/91.f)+.31f*g((p.x-59.f)/55.f)*g((p.y+1220.f)/49.f);
    bed*=1.f-broadShadow;
    bed+=.081f*ss(1083.f,1166.f,r)*ss(1341.f,1170.f,r)*(.53f+age)+ss(1260.f,1142.f,r)*ss(1007.f,1162.f,r)*.168f*light;
    bed+=.031f*ss(30.f,32.f,t)*ss(1128.f,1017.f,r);
    float cap=ss(-1484.f,-1552.f,p.y)*ss(-43.f,23.f,p.x)*ss(4.3f,14.81f,z);
    float chalk=ss(.713f,.916f,n.z+.33f*dirt+.201f*gravel-.417f*age-.26f*ridge);
    float calcite=.172f+.053f*gravel+.098f*slope+.12f*ridge;
    float etch=fbm(vol,float3(p.x*.038f,(p.y-.402f*p.x+4.18f*ridge)*.216f,77.f),5,.647f);
    float streaked=ss(.338f,.796f,n.z+.26f*dirt+.301f*gravel-.319f*age+.42f*etch-.48f*ridge);
    bed=mix(bed,.093f+.573f*calcite+(.135f*chalk+.189f*streaked)*(.641f+.427f*n.z+.14f*age)+.127f*etch+.087f,cap);
    if(p.y< -1491.f){
        float rimWind=ss(-1531.f,-1549.f,p.y);
        float shelf=ss(7.31f,12.8f,z)*rimWind;
        float split=fbm(vol,float3(p.x*.147f,(p.y-.35f*p.x)*.23f,p.z*.32f),4,.63f);
        float2 signSlope=float2(siteHeight(field,xy-float2(1.08f,0))-siteHeight(field,xy+float2(1.08f,0)),siteHeight(field,xy-float2(0,1.08f))-siteHeight(field,xy+float2(0,1.08f)));
        float3 snowNormal=normalize(float3(signSlope,2.16f));
        float wedge=ss(.741f,.929f,snowNormal.z+.091f*gravel+.211f*etch+.148f*split-.217f*ridge+.086f*n.z);
        float snowfield=.582f+.039f*age+.112f*dirt+.047f*gravel+.052f*split+.074f*snowNormal.z;
        float soot=.131f+.077f*slope+.049f*gravel+.053f*age;
        float seamBand=fbm(vol,float3(p.x*.095f,(p.y+.54f*p.x)*.48f,p.z*.22f),4,.617f);
        float fracture=ss(.156f,.414f,seamBand+.36f*etch+.27f*gravel+.12f*split+.413f*ridge-.59f*(snowNormal.z-.81f));
        float ice=mix(soot,snowfield,wedge*(1.f-.79f*fracture));
        ice+=.081f*ss(-1611.f,-1663.f,p.y);
        ice-=.178f*ss(-51.f,-107.f,p.x);
        ice-=.036f*ss(-1612.f,-1564.f,p.y)*ss(1.f,57.f,p.x);
        bed=mix(bed,ice,shelf*.946f);
        float lee=ss(-1581.f,-1624.f,p.y)*ss(-92.f,-73.f,p.x)*ss(-48.f,-69.f,p.x);
        bed+=lee*(.267f+.171f*gravel);
    }
    float cut=ss(1002.f,1009.f,r)*ss(1460.f,1230.f,r);
    bed=mix(bed,bed*.75f+.082f+.062f*ridge,cut*.71f);
    bed+=cut*(.048f*gravel+.044f*stripes)*ss(.161f,.574f,track);
    float shelfSnow=g((p.y+1127.f+.024f*p.x)/34.f)*ss(1182.f,1083.f,r);
    bed+=shelfSnow*(.115f+.088f*ridge+.042f*gravel);
    bed+=.069f*g((p.y+1063.f)/22.f)*(.51f+age)*(.62f+dirt);
    float yard=ss(999.3f,1012.f,r)*ss(1452.f,1403.f,r);
    if(yard>.0001f){
        float bank=ss(1.19f,5.96f,dist+1.13f*gravel+.45f*stripes);
        float snowWind=fbm(vol,float3(p.x*.051f,p.y*.074f,16.1f),6,.686f);
        float capLight=ss(.636f,.941f,n.z+.247f*gravel+.319f*snowWind+.135f*ridge-.184f*age);
        float flatSnow=ss(.54f,.74f,n.z+.43f*gravel+.127f*ridge);
        float exposed=ss(1259.f,1309.f,-p.y)*ss(1428.f,1394.f,-p.y);
        float ridgeLeft=g((p.y+1289.f+.121f*p.x+5.f*ridge)/13.f)*g((p.x+23.f)/97.f);
        float spoilBank=g((p.y+1169.f+.019f*p.x)/7.1f)+ridgeLeft;
        float open=ss(-.16f,.28f,snowWind+.219f*age+.009f*p.x+.126f*gravel);
        float powder=g((p.y+1061.f-.017f*p.x)/41.f)*open;
        float cleared=.223f+.092f*age+.033f*gravel+.027f*dirt+.079f*ridge;
        cleared+=capLight*(.234f+.123f*snowWind+.119f*age);
        cleared+=flatSnow*(.04f+.013f*exposed+.132f*powder);
        cleared+=.013f*exposed+.056f*dirt+.052f*ss(-16.f,171.f,p.x);
        cleared*=1.f-saturate(spoilBank)*(.483f-.26f*snowWind);
        float wore=fbm(vol,float3((lane+ridge*.26f)*1.81f,p.x*.051f,11.91f),5,.69f);
        float tram=ss(.072f,.012f,seam(lane*1.149f+.137f*wore))+.61f*ss(.063f,.012f,seam(lane*.448f+.116f*gravel));
        float salted=.191f+.103f*stripes+.047f*gravel+.16f*tram+.073f*grit+.081f*wore;
        salted+=.108f*ss(.47f,.787f,wore+.64f*grit)+.071f*ss(1273.f,1012.f,r);
        salted*=1.f-.153f*ss(.137f,.226f,wheel)*ss(.462f,.341f,wheel);
        float lip=g((dist-1.79f+.67f*gravel)/1.83f);
        float clearedRoad=mix(salted,cleared,bank)+lip*(.153f+.029f*dirt+.149f*gravel);
        float district=ss(1161.f,1213.f,-p.y)*ss(1456.f,1418.f,-p.y);
        float inner=ss(1147.f,1094.f,-p.y);
        clearedRoad*=1.f-.113f*district*bank;
        clearedRoad+=ss(1374.f,1393.f,r)*ss(1415.f,1404.f,r)*(-.047f+.114f*gravel+.147f*tram);
        clearedRoad*=(1.f-.344f*inner*bank*ss(30.f,31.81f,t))*(1.f-.146f*inner*ss(29.67f,27.f,t));
        bed=mix(bed,clearedRoad,yard*.811f);
    }
    float exposed=ss(-1548.f,-1601.f,p.y)*ss(-22.f,56.f,p.x);
    bed+=.043f*exposed;
    float tireWidth=length((p.xy-float2(-61,-1431))*float2(.681,1));
    float yardRing=ss(88.f,109.f,tireWidth)*ss(162.f,133.f,tireWidth)*ss(-73.f,-131.f,p.x);
    bed*=1.f-yardRing*(.114f+.186f*seam(tireWidth*.87f+.41f*dirt));
    bed-=.068f*ss(-1456.f,-1558.f,p.y)*ss(-93.f,-133.f,p.x);
    float3 color=float3(.947f,.999f,1.03f)*bed+float3(.014f,.046f,.066f);
    if(p.y> -562.f || abs(p.x)>628.f)color=alloy(.254f+.062f*gravel+.14f*dirt);
    if(world.y> -1353.f && world.y< -781.f && abs(world.x)<485.f){
        float w=ss(-1353.f,-1291.f,world.y)*ss(-781.f,-864.f,world.y);
        color=mix(color,apronSurface(world,n,t,vol),w);
    }
    return color;
}
