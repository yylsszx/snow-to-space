// A height field built at initialisation, sampled by both camera and light rays.
inline float2 alpine(float2 xy,Volume vol){
    float2 q=xy/582.f+float2(6.71f,4.14f);
    float3 vector=turbulence(vol,float3(q*1.48f,2.92f));
    float2 p=q+vector.xy*.31f;
    float3 v=random4(vol,float3(p*.84f,13.8f)).xyz;
    float basin=fbm(vol,float3(p*.81f,41.5f),4,.54f);
    float summits=.7f+basin;
    float total=0.f,carry=1.f,weight=.62f;
    float2 shear=float2(.08f,.17f);
    for(int i=0;i<10;i++){
        float4 m=random4(vol,float3(p,8.52f+3.4f*i));
        float ridge=1.f-abs(m.x*.98f+m.y*1.02f-1.f);
        float k=ss(.19f,.993f,ridge);
        total+=weight*(k-.41f)*carry;
        carry=.49f+.51f*ss(.05f,.84f,k*carry);
        p+=shear*(m.w-.5f);
        p=rot(p,1.246f)*2.107f+float2(51,12);
        weight*=.501f;
    }
    float r=length(xy);
    float edge=ss(1002.f,1414.f,r+total*49.f);
    float bend=xy.y+.062f*xy.x;
    float site=ss(-2300.f,-1933.f,bend)*ss(-667.f,-995.f,bend)*ss(1380.f,594.f,abs(xy.x));
    float belt=.73f+.49f*g((r-1980.f)/674.f)+.45f*ss(3059.f,4225.f,r);
    float height=(58.f+283.f*total+121.f*summits)*belt;
    height*=.88f+.14f*ss(1855.f,2280.f,r);
    height*=1.f-.26f*g((xy.x+52.f)/965.f)*ss(983.f,1432.f,xy.y);
    height+=52.f*g((xy.y-1560.f)/310.f)*g((xy.x-1328.f)/390.f);
    height+=79.f*g((r-2050.f)/611.f)*ss(.36f,.9f,v.z);
    float ridges=xy.y*.0038f+xy.x*.00436f+1.14f*vector.r+3.16f*total;
    float outcrop=ss(-.32f,.98f,cos(ridges)*.61f+2.5f*(v.z-.5f));
    height+=124.f*outcrop*ss(1138.f,1547.f,r);
    height*=1.f-.33f*ss(.45f,.72f,v.y)*ss(1410.f,1740.f,r);
    height*=edge*(1.f-site)*(1.f-.264f*g((xy.x+1514.f)/756.f)*ss(311.f,958.f,xy.y));
    height*=1.f-.223f*ss(329.f,1044.f,xy.y);
    height*=1.f-.124f*ss(244.f,779.f,xy.y)*g((abs(xy.x)-1411.f)/985.f);
    float ring=ss(1004.f,1238.f,r)*ss(2331.f,1617.f,r)*ss(-1080.f,20.f,xy.y);
    height+=ring*(36.f+26.f*fbm(vol,float3(xy*.008f,6.1f),5,.571f)+13.1f*fbm(vol,float3(xy*.033f,48.11f),4,.604f));
    height+=ss(1643.f,2390.f,xy.y)*(163.f+79.f*total+66.f*vector.y)*ss(1161.f,294.f,abs(xy.x+1216.f));
    height*=1.f-.293f*ss(-328.f,-1009.f,xy.x)*ss(-889.f,244.f,xy.y);
    // Looking northwest from station 03 the sight line crosses two ridges.
    // Both share the ground elevation field, including the low rim at their foot.
    if(xy.x< -470.f && xy.y> -832.f) {
        float cut=ss(-470.f,-903.f,xy.x)*ss(-832.f,-471.f,xy.y);
        float relief=fbm(vol,float3(xy*.019f,7.84f),6,.57f);
        float fractures=fbm(vol,float3(xy*.046f,23.14f)+.31f*vector,5,.607f);
        float x=xy.x+39.f*vector.x+19.f*fractures;
        float y=xy.y+49.f*vector.z+17.f*relief;
        float ramp=y-1740.f-.22f*(x+1171.f);
        float roof=364.f+42.f*g((x+2172.f)/184.f)+29.f*g((x+1598.f)/174.f)+.054f*(x+1683.f);
        roof+=39.f*total+44.f*vector.y-21.f*abs(1.1f*relief)+16.f*fractures;
        float foot=roof-max(-.448f*ramp,.291f*ramp);
        float A=258.f-max(.47f*(x+1253.f),-.85f*(x+1253.f))-abs(y-247.f+.523f*(x+1253.f))*.38f;
        float B=243.f-abs(x+1193.f)*.461f-abs(y-553.f+.137f*(x+1193.f))*.407f;
        float C=251.f-abs(x+1037.f)*.681f-abs(y-723.f-.394f*(x+1037.f))*.452f;
        float D=237.f-abs(x+1374.f)*.471f-abs(y+108.f+.721f*(x+1374.f))*.71f;
        float E=229.f-abs(x+833.f)*.541f-abs(y-921.f+.368f*(x+833.f))*.553f;
        float rock=max(max(A,B),max(max(C,D),E));
        rock+=34.f*relief+28.f*fractures+23.f*total+13.f*vector.z;
        float snow=36.f+14.f*vector.y+15.f*relief+12.f*fractures+31.f*g((r-1190.f)/227.f);
        snow*=ss(1000.f,1093.f,r);
        height=mix(height,max(max(height*.84f,snow),max(foot,rock)*edge),cut);
    }
    return float2(height,v.z);
}
kernel void bake(Target dst [[texture(0)]],Volume vol [[texture(1)]],uint2 id [[thread_position_in_grid]]){
    float2 p=((float2(id)+.5f)/float(dst.get_width())-.5f)*10240.f;
    float2 h=alpine(p,vol);
    h.y=spoil(p*.1f+float2(0,-1255),vol);
    dst.write(float4(h,0,0),id);
}
// The road survey gives way to a wider mountain belt as the viewpoint rises.
// This second level is prepared while the surrounding land is out of sight.
kernel void aerial(Target dst [[texture(0)]],Volume vol [[texture(1)]],constant Frame& f [[buffer(0)]],uint2 id [[thread_position_in_grid]]){
    float2 p=((float2(id)+.5f)/float(dst.get_width())-.5f)*10240.f;
    // Keep the near resolution while reserving the outer texels for
    // terrain seen only once the viewpoint is above the cloud layer.
    float2 beyond=max(0.f,abs(p)-2700.f);
    p+=sign(p)*beyond*beyond*.00172f;
    float r=length(p);
    float2 u=rot(p,.53f);
    float3 w=float3(u/float2(718,903),4.57f);
    float3 low=turbulence(vol,w*.81f);
    float3 q=w+low*.29f+.073f*turbulence(vol,w*2.12f+1.24f);
    float broad=fbm(vol,q*.74f,5,.53f);
    float amplitude=1.f;
    float count=0.f;
    float weight=.58f;
    for(int k=0;k<8;k++){
        float4 cell=random4(vol,q);
        float walls=1.f-abs((cell.r-.5f)*1.72f+.69f*(cell.b-.5f));
        float steep=ss(.039f,.98f,walls);
        count+=weight*(steep-.48f)*amplitude;
        amplitude*=.26f+.92f*steep;
        q=turn(q)*2.013f+float3(11,7.31,23)+.231f*cell.yzw;
        weight*=.521f;
    }
    // The two parallel ranges are not concentric with the borehole. The
    // main spurs are triangulated from the notches in the receding skyline.
    float scratch=fbm(vol,w*23.f+low*3.11f,5,.55f);
    float2 hxy=p+69.f*low.xy+24.f*turbulence(vol,w*5.83f+14.f).xy+7.f*turbulence(vol,w*23.f).xy;
    float x=hxy.x,y=hxy.y;
    float dx=x+1601.f-.135f*y-53.f*sin(y*.0067f)-48.f*count;
    float crown=174.f+134.f*g((y-183.f)/246.f)+56.f*g((y+757.f)/467.f);
    float toe=ss(2084.f,978.f,abs(y+346.f));
    float west=crown-max(-.421f*dx,.981f*dx)-.163f*max(0.f,abs(y)-923.f);
    float lateral=y-208.f+.31f*dx;
    west=max(west,274.f-.73f*abs(lateral)-.529f*abs(dx-49.f));
    west=max(west,172.f-1.13f*abs(x+1403.f+.17f*(y+344.f))-.28f*abs(y+366.f));
    west=max(west,254.f-.74f*abs(x+1817.f+.073f*y)-.293f*abs(y+1096.f));
    west=max(0.f,west*toe);
    float ridge=x-1561.f-.18f*y;
    float north=258.f-max(-.334f*ridge,1.74f*ridge)-.251f*abs(y-292.f+.413f*ridge);
    float jaw=142.f-.312f*abs(x-1192.f+.317f*y)-.18f*abs(y+71.f);
    float spur=x-1471.f-.224f*(y+723.f);
    float south=367.f-max(-.471f*spur,1.119f*spur)-.411f*abs(y+827.f-.623f*spur);
    south=max(south,211.f-1.21f*abs(x-1724.f+.361f*(y+676.f))-.237f*abs(y+791.f));
    float far=283.f-max(-.291f*ridge,.563f*ridge)-.317f*abs(y-942.f);
    float east=max(0.f,max(max(north,far),max(jaw,south)));
    float rock=ss(7.f,151.f,max(east,west));
    float near=max(west,east)+32.f+27.f*broad+21.f*low.x;
    near+=(62.f+67.f*rock)*count+2.76f*scratch+29.f*fbm(vol,w*5.f+low,4,.526f);
    near+=34.f*ss(.136f,.386f,broad+low.y)*g((x-1196.f)/421.f);
    near-=.053f*max(0.f,abs(x)-1636.f);
    // Long glacial cuts run through an unbroken plain beyond the local peaks.
    float3 wide=float3(p/2121.f,5.76f);
    float3 angle=turbulence(vol,wide*1.461f+2.67f);
    float2 sheet=p+461.f*angle.xy+74.f*low.xy+51.f*count;
    float river=sheet.x-2311.f+.428f*sheet.y+.061f*abs(sheet.y);
    float dy=sheet.y-731.f+.491f*sheet.x;
    float spine=481.f-max(-.233f*river,.739f*river)-.092f*abs(sheet.y+1758.f);
    float edge=342.f-.37f*abs(sheet.x+2760.f+.69f*sheet.y)-.11f*abs(sheet.y-120.f);
    float back=438.f-.29f*abs(dy)-.116f*abs(sheet.x+2126.f);
    float flank=sheet.x-6446.f+.62f*sheet.y;
    float range=548.f-.32f*abs(flank)-.11f*abs(sheet.y-46.f);
    float fissure=abs(fbm(vol,wide*.71f+angle*.217f,5,.511f));
    float folded=max(max(spine,edge),max(back,range));
    float outer=max(0.f,folded)+(127.f+201.f*count+71.f*broad+81.f*angle.z)*ss(-592.f,-87.f,folded);
    outer+=63.f+169.f*ss(.316f,.059f,fissure)+62.f*angle.y;
    outer*=1.f-.73f*ss(.216f,.44f,fissure)*ss(3921.f,5264.f,r);
    float ramp=ss(-671.f,-341.f,y)*ss(618.f,327.f,y)*ss(711.f,920.f,x);
    near*=1.f-.47f*g((x-1031.f)/172.f)*ramp;
    float apronLight=g((x-1241.f)/244.f)*g((y-61.f)/533.f);
    float band=ss(1003.f,1114.f+86.f*ramp,r+count*36.f);
    // Spur-and-gully relief is stretched in the fall line, perpendicular
    // to the two ridges. Short fractures scatter off the sides of the limbs.
    float2 lobe=hxy-float2(1661,-916);
    float spread=length(lobe);
    float ridges=fbm(vol,float3(6.7f*lobe/max(spread,.01f),spread*.00431f)+low*.37f,5,.553f);
    float rockRays=g(spread/473.f)*ss(24.f,137.f,spread);
    float run=fbm(vol,float3(hxy.x*.00286f,(hxy.y+.147f*abs(hxy.x)+14.3f*scratch)*.0178f,3.722f),5,.637f);
    near+=27.f*run+rockRays*69.f*ridges-apronLight*18.f;
    near+=max(0.f,96.f-abs(x+1614.f+.19f*y)*.69f-abs(y-168.f-.462f*(x+1614.f))*.891f);
    float2 peak=sheet-float2(5128,-1187);
    float radial=length(peak);
    float2 dir=peak/max(radial,1.f);
    float striae=fbm(vol,float3(dir*9.41f+.63f*angle.xy,radial*.00081f),6,.572f);
    float slope=838.f-.413f*abs(peak.y+.319f*peak.x)-.25f*abs(peak.x);
    slope+=striae*296.f*ss(86.f,577.f,radial)+.11f*(peak.y-.67f*peak.x)+126.f*count;
    float ribs=fbm(vol,float3(sheet.x*.00434f,sheet.y*.00114f,11),5);
    float southern=481.f-.423f*abs(sheet.x+299.f+.51f*(sheet.y+4753.f))-.23f*abs(sheet.y+4609.f);
    float glacier=543.f-.169f*abs(sheet.x+5072.f)-.47f*abs(sheet.y+128.f-.37f*sheet.x);
    outer=max(outer,max(slope,max(southern,glacier)+171.f*ribs));
    outer+=ss(2444.f,3731.f,r)*(194.f*fbm(vol,wide*2.74f+angle*.49f,5,.596f)+72.f*count+4.12f*scratch);
    float h=band*clamp(mix(near,outer,ss(1832.f,2491.f,r+212.f*count)),9.f,822.f);
    h+=ss(1000.f,1021.f,r)*g((r-1094.f)/74.f)*(11.f+13.f*count+7.f*scratch);
    float exposure=-.46f;
    if(max(abs(p.x),abs(p.y))<2125.f && r>=996.f){
        float influence=ss(2124.f,1810.f,abs(p.x))*ss(2014.f,1587.f,abs(p.y));
        float2 bend=7.1f*low.xy+float2(5.6f*count,3.8f*scratch);
        float detail=fbm(vol,float3((p+bend)*.0371f,13.7f),5,.596f);
        float4 chips=random4(vol,float3(p*.013f,9.043f));
        float frost=fbm(vol,float3(p*.0167f+chips.rg*.34f,21.3f),5,.591f);
        float drifts=ss(1023.f,1193.f,r);
        float2 surface=plateauDetail(p,vol,detail,frost,scratch);
        exposure=surface.y;
        float crest=terraceHeight(p+bend*drifts)+surface.x*drifts;
        crest=max(2.f+detail*5.7f,crest)*ss(1003.f,1026.f,r);
        h=mix(h,crest,influence);
    }
    // Lower the outlying spurs into the glacial basin below the southerly
    // cloud layer. Retain their relief scale in the material field.
    float lowers=ss(1726.f,2321.f,r);
    if(lowers>0.f){
        float level=32.f+.053f*p.y;
        float minor=g((p.x-4267.f)/1296.f)*g((p.y+1056.f)/1264.f);
        float iceLimit=243.f+.066f*p.y+minor*34.f+22.f*count;
        float foot=level+.226f*h+21.f*count+12.f*broad;
        float head=ss(408.f,707.f,h);
        float lower=mix(foot,min(iceLimit,level+.277f*h),head*.768f);
        float rough=lower+12.f*run+9.f*scratch;
        exposure=mix(exposure,h,ss(2120.f,2420.f,r));
        h=mix(h,max(.6f,rough),lowers);
    }
    if(r>2178.f&&r<12527.f){
        float ridge=shelfRelief(p,vol);
        float influence=ss(2794.f,3821.f,r)*ss(12527.f,9721.f,r);
        float base=19.f+7.f*count+11.2f*broad+2.46f*scratch;
        float relief=max(.342f*min(h,211.f),ridge);
        float floor=base+max(.0f,relief);
        h=mix(h,floor,influence);
        exposure=mix(exposure,relief*1.39f,influence);
    }
    float divide=divideMix(p);
    float face=0.f;
    if(divide>0.f){
        float2 fault=iceDivides(p,vol);
        float d=divide*ss(.0f,.61f,divide);
        h=max(1.26f,h+fault.x*d);
        face=fault.y;
    }
    float apron=ss(1231.f,1112.f,p.y)*ss(221.f,103.f,abs(p.x+21.f))*ss(937.f,986.f,p.y);
    h=mix(h,5.f+4.31f*count+3.1f*scratch,apron);
    dst.write(float4(max(0.f,h),exposure,face,1),id);
}
inline float heightAt(Image field,float2 p,bool aerialPass){
    if(aerialPass){
        float2 far=max(0.f,abs(p)-2700.f);
        p=sign(p)*(min(abs(p),2700.f)+(sqrt(1.f+.00688f*far)-1.f)/.00344f);
    }
    return field.sample(linearClamp,p/10240.f+.5f).r;
}
inline float3 shadeRange(Image field,Volume vol,float3 p,float3 rd,float t){
    float2 u=p.xy;
    bool wide=t>44.8f;
    float stepSize=wide?max(2.5f,length(u)*.00109f):2.5f;
    float h=heightAt(field,u,wide);
    float hx=heightAt(field,u+float2(stepSize,0),wide);
    float hy=heightAt(field,u+float2(0,stepSize),wide);
    float ax=heightAt(field,u-float2(stepSize,0),wide);
    float ay=heightAt(field,u-float2(0,stepSize),wide);
    float3 N=normalize(float3(ax-hx,ay-hy,2.f*stepSize));
    float slope=N.z;
    float shadow=0.f,ao=0.f;
    float3 sun=normalize(float3(-.78f,-.245f,.76f));
    float2 tangent=normalize(sun.xy);
    for(int i=0;i<13;i++){
        float d=4.1f*pow(1.514f,float(i));
        float z=heightAt(field,u+tangent*d,wide);
        shadow=max(shadow,(z-h)/d);
        if(i<9)ao+=max(0.f,(z+heightAt(field,u-tangent*d,wide)-2.f*h)/d);
    }
    float direct=ss(1.18f,.81f,shadow);
    float occ=exp(-.097f*ao);
    float3 bend=p*float3(.082f,.096f,.19f);
    bend.z+=bend.x*.53f+bend.y*.38f;
    float fine=fbm(vol,bend,6,.57f);
    float age=fbm(vol,p*.024f,4);
    float cracks=ss(.02f,.204f,abs(fine+.3f*age));
    float nearRim=ss(2498.f,1641.f,length(u))*ss(38.f,31.f,t);
    float snow=ss(.491f,.653f,slope+.183f*fine+.275f*age+.042f*cracks-.012f*nearRim);
    snow=max(snow,.46f*ss(.24f,.58f,age+.51f*fine));
    float light=.334f+.105f*N.z+.399f*direct*saturate(dot(N,sun));
    float wind=fbm(vol,p*float3(.0062f,.0065f,.012f),4,.65f);
    snow=mix(snow,0.f,ss(-.26f,-.52f,wind+.36f*age-.055f*fine));
    snow=ss(.28f,.739f,snow+.11f*age);
    float stone=(.323f+.164f*cracks+.121f*age+.152f*fine)*(.92f+.18f*N.z);
    float dust=.884f+.15f*age+.055f*fine;
    float ash=mix(stone,dust,snow);
    light*=1.f-.24f*ss(.138f,.418f,wind-.44f*age);
    float value=ash*occ*light+.058f*snow*slope;
    float valley=g((length(u)-1163.f)/667.f)*ss(110.f,-301.f,u.x)*.337f;
    valley+=g((u.x+725.f)/641.f)*g((u.y-1827.f)/541.f)*.157f;
    value*=1.f-valley;
    float3 col=float3(.963f,1.005f,1.008f)*value+float3(.025f,.059f,.082f)*(1.f-.79f*direct+.97f*valley)+float3(.005,.017,.026)*(1.f-snow);
    float shadowLine=ss(-341.f,-1582.f,u.x)*ss(23.f,25.f,t)*ss(34.21f,29.f,t);
    col+=.066f*shadowLine;
    col+=.031f*ss(21.f,23.f,t)*ss(32.f,26.f,t);
    col+=.087f*ss(46.14f,48.63f,t)*ss(51.14f,49.6f,t)*ss(.22f,.79f,u.x/1640.f);
    if(t>44.8f){
        float radius=length(p.xy);
        float2 outlying=max(0.f,abs(u)-2700.f);
        float2 grid=sign(u)*(min(abs(u),2700.f)+(sqrt(1.f+.00688f*outlying)-1.f)/.00344f);
        float2 material=field.sample(linearClamp,grid/10240.f+.5f).gb;
        float priorHeight=material.x;
        float2 coord=p.xy;
        float divide=divideMix(coord);
        float3 junction=p;
        p.z=mix(p.z,priorHeight,ss(2121.f,2371.f,radius));
        float3 belt=float3(.0039f*p.x,.00291f*p.y,.00631f*p.z);
        float ridge=fbm(vol,belt,5,.579f);
        float3 broken=turbulence(vol,belt*4.17f);
        float chip=fbm(vol,p*float3(.041f,.062f,.083f)+.41f*broken,4,.563f);
        float faults=fbm(vol,float3((p.x+.417f*p.y)*.016f,p.y*.007f,p.z*.076f),5,.616f);
        float joint=ss(.23f,.442f,.69f*ridge+.46f*age+.18f*chip+.21f*wind+.391f*faults-.134f*N.y);
        float east=ss(-1131.f,812.f,p.x);
        float crown=ss(103.f,261.f,p.z);
        float score=slope-.13f*N.y+.262f*wind+.267f*ridge+.251f*chip+.26f*age-.28f*joint;
        float rock=ss(.693f,.561f,score);
        float flow=ss(-1484.f,-1761.f,p.x+.112f*p.y+63.f*wind)*g((p.y+437.f)/1238.f);
        float plates=ss(.13f,.417f,.72f*age+.47f*wind+.392f*ridge+.361f*chip+.241f*faults-.06f*N.z);
        rock=max(rock,.931f*plates*(1.f-.71f*flow));
        float dust=.824f+.031f*chip+.064f*wind+.057f*ridge+.028f*faults;
        float stone=.241f+.084f*chip+.097f*age+.072f*wind+.093f*faults+.083f*slope;
        float relief=ss(-.279f,.671f,-N.x+.234f*N.y+.481f*slope+.056f*chip);
        float snow=mix(dust,stone,rock);
        float fall=.22f+.21f*slope+.563f*relief*(.09f+.91f*direct);
        float lit=ss(-.23f,.11f,wind+.36f*ridge+.16f*age);
        float value=snow*fall*occ*(.92f+.081f*lit);
        value*=1.f-.201f*ss(17.f,-89.f,p.x)*g((p.x+1243.f)/519.f);
        value+=.033f*crown-.089f*joint*flow;
        float v=ss(1794.f,2392.f,radius);
        float shade=g((p.x-2007.f)/583.f)*g((p.y-459.f)/1124.f);
        float basin=g((p.y+1557.f)/866.f)*g((p.x+91.f)/526.f);
        float side=ss(-751.f,-1422.f,p.x)*g((p.x+1262.f)/362.f);
        float sun=.213f+.776f*east+.47f*flow-.71f*shade-.31f*basin-.214f*side;
        float3 shadowSnow=float3(.19,.244,.289)+.056f*ridge+.064f*wind+.021f*chip;
        float3 tinted=value*float3(.951,.991,1.f)+float3(.018,.043,.061);
        float dark=saturate(.67f-.58f*sun+.21f*joint+.13f*v);
        col=mix(tinted,shadowSnow,dark);
        col+=float3(.152,.143,.127)*saturate(sun)*(1.f-.59f*rock);
        col+=.083f*flow*(1.f-.72f*rock);
        col+=float3(.011,.028,.046)*ss(-61.f,-1217.f,p.x)*(1.f-flow);
        float southern=ss(-299.f,-949.f,u.y+136.f*wind)*ss(-1460.f,-389.f,u.x);
        float eastBank=ss(447.f,1100.f,u.x)*g((radius-1086.f)/187.f)*ss(-586.f,-119.f,u.y);
        float upwell=g((p.x-1281.f)/341.f)*g((p.y-61.f)/516.f);
        float innerWest=g((p.x+1436.f)/236.f)*g((p.y-222.f)/1203.f);
        float crest=ss(.137f,.369f,wind+.431f*age+.681f*chip+.113f*faults);
        col=mix(col,float3(.696f,.739f,.776f)+.11f*wind+.08f*chip,.579f*eastBank*(1.f-.821f*crest));
        col+=float3(.049,.041,.032)*upwell;
        col+=innerWest*(.023f+.136f*ss(-.176f,.29f,wind+.681f*ridge+.461f*faults)*ss(-.41f,.073f,N.x));
        col-=.114f*flow*g((p.x+1877.f)/317.f);
        float3 cool=float3(.204,.263,.309)+.083f*ridge+.091f*wind+.043f*chip+.106f*relief*direct;
        col=mix(col,cool,southern*(.698f-.194f*crest-.221f*ss(154.f,364.f,p.z)));
        col-=.093f*ss(1391.f,2216.f,radius)*ss(1941.f,-266.f,p.y)*ss(-1573.f,461.f,p.x);
        col-=.157f*ss(1463.f,1826.f,radius)*g((p.x-1832.f)/1127.f)*g((p.y-1477.f)/916.f);
        col=mix(col,float3(.236,.294,.326)+.081f*wind+.087f*ridge+.069f*relief,
            ss(2147.f,4123.f,radius)*(.413f+.166f*rock));
        float distant=ss(1261.f,2374.f,radius)*ss(3211.f,1867.f,u.y);
        float prior=ss(1616.f,2201.f,radius)*ss(3097.f,1941.f,radius);
        float clearSnow=ss(-1.f,.36f,-N.x+.19f*N.z+.33f*age+.27f*faults);
        float frost=ss(.14f,.43f,wind*.63f+ridge*.31f+.24f*age-.42f*N.x);
        float peak=g((u.x-4691.f)/1964.f)*g((u.y+1086.f)/1491.f);
        float incline=g((u.x-.417f*u.y-1806.f)/416.f)*g((u.y+1117.f)/782.f);
        float shoulder=ss(110.f,561.f,p.z)*ss(1597.f,2561.f,radius);
        float3 grayIce=float3(.254,.325,.365)+.049f*ridge+.061f*age;
        float3 rocky=float3(.111,.176,.213)+.116f*wind+.076f*faults+.07f*chip;
        float3 highlights=float3(.641,.661,.666)+.071f*age+.084f*ridge;
        float3 cirque=mix(rocky,highlights,clearSnow*direct*(.37f+.674f*slope));
        cirque-=.057f*ss(.069f,.241f,N.x+.33f*faults+.34f*age);
        col=mix(col,grayIce,distant*(.346f+.34f*ss(374.f,121.f,p.z)));
        col=mix(col,cirque,ss(1974.f,3258.f,radius)*(.57f*shoulder+.41f*peak));
        col=mix(col,cirque,ss(-53.f,-933.f,p.y)*ss(356.f,1741.f,u.x)*prior*.53f);
        col+=.201f*incline*frost;
        col+=.131f*ss(-1141.f,-1541.f,p.x)*g((p.x+1584.f)/227.f)*ss(.139f,.469f,chip+.316f*age+.19f*ridge);
        col-=.117f*ss(-1196.f,-1779.f,u.x)*g((p.x+2007.f)/519.f)*g((p.y-74.f)/634.f);
        col+=float3(.088,.091,.097)*ss(1138.f,1749.f,p.x)*g((p.x-1572.f)/594.f)*g((p.y+588.f)/631.f)*(.23f+.91f*frost);
        float westCrest=g((p.x+1647.f-.203f*p.y-44.f*ridge-59.f*wind)/106.f)*g((p.y+413.f)/885.f);
        float ribbons=ss(-.116f,.228f,wind+.691f*ridge+.29f*chip-.663f*N.x+.13f*faults);
        float snowFace=ss(-1421.f,-1671.f,p.x-.08f*p.y)*g((p.x+1721.f)/286.f)*g((p.y+641.f)/839.f);
        float3 whiteIce=float3(.69,.733,.751)+.073f*wind+.046f*ridge+.027f*chip;
        col=mix(col,whiteIce,saturate((.62f*westCrest+.537f*snowFace)*(.179f+.83f*ribbons)));
        float shadeLine=g((u.x+1578.f-.123f*p.y)/156.f)*g((u.y-338.f)/588.f);
        col+=shadeLine*(.107f*frost+.037f*(wind+.571f*chip));
        float capNE=ss(981.f,1549.f,u.x)*g((u.y-279.f)/673.f)*g((u.x-1594.f)/386.f);
        col=mix(col,cirque,capNE*.486f);
        float inlet=g((p.x+.351f*p.y-1546.f)/343.f)*g((p.y+978.f)/1326.f);
        col+=inlet*(.207f*ribbons+.131f*ridge+.066f*age);
        float height=ss(101.f,418.f,p.z+81.f*ridge);
        float far=ss(1937.f,3141.f,radius);
        float sparkle=ss(-.149f,.381f,.53f*wind-.451f*N.x-.373f*N.y+.427f*ridge+.391f*age);
        col+=.226f*height*far*sparkle;
        col-=far*.131f*(1.f-height)*ss(.07f,.49f,wind+.267f*chip-.481f*ridge);
        col-=float3(.032,.034,.031)*distant*ss(21.f,972.f,u.x)*ss(-486.f,-1337.f,u.y);
        float eastSun=ss(671.f,1057.f,p.x)*ss(-797.f,-177.f,p.y);
        float rim=ss(969.f,1033.f,radius)*ss(1846.f,1117.f,radius);
        float shadeLap=ss(.073f,.397f,.76f*ridge+.43f*wind+.479f*chip+.17f*age+.39f*N.x+.34f*faults);
        col-=eastSun*(.051f+.134f*shadeLap+.088f*rim);
        col-=float3(.059,.036,.016)*g((p.x+1413.f)/524.f)*ss(-1548.f,-57.f,p.y)*ss(1927.f,1311.f,radius);
        col-=.048f*ss(-1201.f,-1771.f,p.x)*g((p.y-81.f)/1078.f);
        float distantGlow=ss(1856.f,3996.f,radius);
        float clearRidge=ss(.126f,.441f,-.58f*N.x+.347f*N.y+.33f*age+.47f*ridge+.193f*faults);
        float shield=ss(211.f,547.f,p.z)+.223f*ss(-.177f,.117f,N.x-.17f*age);
        float striation=ss(107.f,479.f,p.z)*ss(391.f,1528.f,p.x);
        float3 iceSheet=float3(.188f,.254f,.305f)+.077f*ridge+.049f*wind;
        float3 illuminated=float3(.61f,.689f,.727f)+.08f*ridge;
        float storm=saturate(.38f*height+.56f*clearRidge+.27f*shield+.144f*striation);
        float3 frozen=mix(iceSheet,illuminated,ss(.611f,1.11f,storm));
        col=mix(col,frozen,distantGlow*.837f);
        col+=.115f*incline*ss(-.31f,.061f,-N.x+.44f*age);
        float outer=ss(2641.f,4178.f,radius);
        float shelf=ss(2986.f,4334.f,p.x)*ss(7897.f,6291.f,p.x)*ss(1136.f,-372.f,p.y)*ss(-4627.f,-3059.f,p.y);
        float3 cap=mix(iceSheet,illuminated,.163f+.095f*ridge+.053f*wind);
        float wall=saturate(.43f-.88f*N.x-.36f*N.y+.38f*faults+.09f*chip);
        float3 fresh=mix(float3(.081,.134,.186),float3(.768,.794,.803),wall*direct*occ);
        float crestLine=ss(48.f,257.f,priorHeight);
        float3 blade=float3((p.x+.89f*p.y)*.00681f,p.y*.00119f+.27f*age,p.z*.001381f+4.2f);
        float bladeLight=fbm(vol,blade+.187f*broken,5,.547f);
        float ledge=ss(-.184f,.132f,.731f*bladeLight-.357f*N.x+.174f*N.y+.19f*ridge+.08f*wind);
        float3 opaque=mix(float3(.045,.091,.132),float3(.798,.833,.847),ledge*(.587f+.396f*direct));
        fresh=mix(fresh,opaque,shelf*.91f);
        cap+=shelf*(.079f*wind+.093f*ridge+.043f);
        col=mix(col,mix(cap,fresh,crestLine),outer*.934f);
        col+=shelf*(.034f+.089f*ridge);
        float service=ss(1037.f,1087.f,u.y)*ss(1543.f,1223.f,u.y)*ss(26.f,-136.f,u.x)*ss(-545.f,-341.f,u.x);
        col*=1.f-service*(.47f+.18f*wind);
        float plateau=ss(2120.f,2010.f,radius)*ss(2111.f,1816.f,abs(p.x))*ss(1471.f,861.f,abs(p.y))*ss(407.f,814.f,abs(p.x));
        if(plateau>0.f)col=mix(col,plateauSnow(field,vol,p,N,direct),plateau);
        float shadeValley=ss(2661.f,1819.f,-p.x)*ss(1659.f,2136.f,-p.x);
        col+=shadeValley*.139f*ss(1098.f,276.f,p.y);
        if(divide>0.f){
            float3 ice=iceFaces(junction,N,material.y,vol);
            col=mix(col,ice,ss(.087f,.918f,divide));
        }
    }
    return col;
}
inline bool traceRange(ViewRay r,Image field,float limit,thread float& hit,bool wide){
    float start=max(0.f,(r.o.z-859.f)/max(.001f,-r.d.z));
    float2 inv=1.f/(r.d.xy+1.e-7f);
    float span=wide?15151.f:5118.f;
    float2 bounds=max((span-r.o.xy)*inv,(-span-r.o.xy)*inv);
    float end=min(limit+(wide?2.f:0.f),min(bounds.x,bounds.y));
    if(r.o.y< -1100.f && r.d.y>0.f && r.o.z<1010.f)start=max(start,(-1051.f-r.o.y)/r.d.y);
    float d=start;
    float last=d;
    int budget=!wide&&r.d.z<.12f&&r.d.z>-.12f?709:246;
    for(int i=0;i<budget;i++){
        float3 p=r.o+r.d*d;
        float z=heightAt(field,p.xy,wide);
        float dh=p.z-z;
        if(dh<.017f){
            if(z<.13f || d>=end)return false;
            for(int j=0;j<8;j++){
                float m=(last+d)*.5f;
                float3 q=r.o+m*r.d;
                if(q.z-heightAt(field,q.xy,wide)<=0.f)d=m;else last=m;
            }
            hit=d;
            return true;
        }
        last=d;
        d+=max(1.67f,.259f*dh)/(1.f+.71f*length(r.d.xy));
        if(d>=end)break;
    }
    return false;
}
