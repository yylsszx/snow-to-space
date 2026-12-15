inline float3 skyLight(float3 rd,float t,Volume vol){
    float3 pos=float3(rd.x*2.68f,rd.z*10.66f,2.4f)+float3(.033f*t,-.004f*t,1);
    float sky=fbm(vol,pos+6.21f,6,.57f);
    float upper=fbm(vol,pos*1.67f+.33f*turbulence(vol,pos*2.11f)+13.39f,6);
    float level=clamp(.593f-.567f*rd.z+.194f*sky+.181f*upper,.212f,.769f);
    float sun=g((rd.x+.393f)*2.54f);
    float haze=g((rd.z-.088f+.043f*sky)*41.f);
    float lobe=ss(.064f,.51f,sky+.53f*upper)*ss(.381f,.096f,rd.z);
    float band=g((rd.z-.281f-.033f*sky)*23.f)*ss(.12f,-.36f,rd.x);
    level+=.092f*band+.065f*g((rd.z-.083f-.013f*upper)*56.f)*sun;
    float high=ss(16.33f,19.62f,t)*ss(25.84f,23.75f,t);
    float rolls=fbm(vol,pos*float3(1.21f,1.03f,1.11f)+8.77f,6,.63f);
    level+=high*(.014f*upper+.037f*rolls+.095f*ss(.02f,.29f,sky+rolls)*sun+.049f*sun);
    level=mix(level,.157f+level*.73f,high);
    level-=.064f*high*sun;
    level+=.071f*high*g((rd.z-.381f+.042f*sky+.027f*rolls)/.041f)*ss(.29f,-.363f,rd.x);
    float wash=ss(15.46f,18.03f,t)*ss(23.57f,21.34f,t);
    level+=wash*(.041f*ss(.31f,.02f,rd.z)+.022f);
    level+=high*.061f*g((rd.z-.137f+.024f*rolls)/.009f)*sun;
    float3 color=float3(.838,.956,1.026)*level+float3(.094,.061,.028)*sun+float3(.154,.128,.096)*(haze+.5f*lobe)*sun;
    // Lower banks of the storm. Their silver edges converge under the high
    // sheet as the camera crests the ridge and reveals the work site.
    if(t>14.f && t<29.f && rd.z>-.11f) {
        float3 q=float3(rd.x,rd.z+.011f*(t-20.f),rd.y)*float3(6.2f,11.f,3.5f);
        float3 p=q+.561f*turbulence(vol,q*.88f+7.47f);
        float rolling=fbm(vol,p,6,.59f);
        float base=fbm(vol,p*2.23f+19.91f,5,.57f);
        float scud=fbm(vol,q*float3(.731f,1.61f,1.f)+14.f,6,.55f);
        float lip=rd.z-.321f-.037f*rolling+.032f*scud-.013f*base;
        float wall=ss(-.017f,.03f,lip+.026f*upper);
        float shade=ss(-.189f,.194f,rolling+.27f*base+.37f*sky);
        float cloud=ss(-.291f,.067f,scud+.58f*upper+.071f*rolling);
        float near=ss(.081f,.291f,rd.z);
        float top=.403f+.043f*shade+.051f*base+.114f*rolling+.091f*sun;
        float low=.49f+.065f*sun+.059f*upper+.09f*scud+.046f*shade-.034f*near;
        float underlayer=g((rd.z-.206f+.031f*scud+.013f*base)/.061f);
        low-=.077f*underlayer*ss(-.24f,.56f,rd.x)*cloud;
        low+=sun*(.117f-.067f*cloud)*g((rd.z-.271f+.026f*scud)/.07f);
        float lit=mix(low,top,wall);
        lit+=.068f*sun*ss(-.061f,-.009f,lip)*ss(.006f,-.018f,lip);
        float horizon=rd.z-.081f-.008f*scud-.0028f*base;
        float streak=g(horizon/.0057f)+.61f*g((horizon-.037f+.011f*rolling)/.011f);
        lit+=sun*(.118f*streak+.041f*g(horizon/.064f))+.062f*ss(.193f,.04f,rd.z);
        lit+=.067f*ss(.48f,.21f,rd.z)*ss(.12f,.43f,base+.471f*scud+.11f*upper)*sun;
        lit+=.062f*ss(.17f,.37f,rd.z)*ss(.02f,-.316f,rd.x)*ss(21.87f,20.34f,t);
        lit+=.136f*ss(.1f,.42f,rd.x)*g((t-15.63f)/.87f);
        float rimLight=g((rd.z-.372f-.036f*scud+.041f*rolling-.012f*base)/.048f);
        float rolloff=ss(-.037f,.21f,scud+.51f*rolling+.38f*base);
        lit+=ss(.073f,.167f,rd.z)*(.046f*rolloff-.049f*cloud-.088f*wall+.129f*sun*rimLight);
        lit+=ss(17.13f,19.1f,t)*ss(22.71f,21.47f,t)*.049f*g((rd.z-.291f+.051f*rolling)/.034f)*sun;
        float arch=rd.z-.295f+.037f*scud-.017f*upper;
        float casting=ss(17.1f,18.43f,t)*ss(24.21f,22.53f,t);
        float gutter=ss(.052f,.178f,rd.z)*ss(.31f,.43f,rd.x);
        lit+=casting*(.089f*g((arch+.007f)/.023f)*ss(.09f,-.24f,rd.x)-.064f*ss(.063f,.219f,rd.z)*ss(-.27f,.11f,rd.x)-.014f*gutter);
        lit+=.035f*ss(.063f,.178f,rd.z)*ss(18.f,19.47f,t)*ss(22.83f,21.37f,t)*ss(.08f,.46f,rd.x);
        float3 layer=lit*float3(.894,.991,1.046)+float3(.084,.055,.021)*sun;
        layer+=float3(.056,.026,.007)*sun*streak;
        float chill=ss(16.29f,17.36f,t)*ss(22.32f,21.04f,t);
        float horizonZ=rd.z-.218f-.071f*rd.x-.058f*scud;
        float breaks=ss(-.107f,.037f,horizonZ-.059f*sky);
        float cloudTop=.577f-.13f*breaks+.064f*sky+.042f*rolls+.059f*rolling+.079f*sun;
        float slit=ss(18.61f,19.91f,t)*ss(21.77f,21.06f,t);
        cloudTop+=slit*(.072f+g((rd.z-.357f+.043f*scud-.121f*rd.x)/.071f)*.089f);
        float2 patch=float2(rd.x+.011f*(t-19.4f),rd.z);
        float overcast=fbm(vol,float3(patch*float2(3.67f,13.4f),9.47f)+.39f*scud,6,.518f);
        float bank=rd.z+.116f*rd.x+.047f*overcast+.024f*rolling;
        cloudTop+=slit*(.013f*ss(-.44f,-.16f,rd.x)+.048f*ss(-.11f,.26f,overcast+.13f*scud)-.011f);
        cloudTop-=slit*.111f*ss(-.213f,-.443f,rd.x);
        cloudTop+=slit*(.073f*g((bank-.34f)/.043f)-.102f*g((bank-.256f)/.064f));
        float3 highCloud=cloudTop*float3(.863,.965,1.034)+float3(.102,.064,.031)*sun;
        layer=mix(layer,highCloud,clamp(.69f*chill+.217f*slit,0.f,.917f));
        float opening=ss(17.86f,19.36f,t)*ss(22.44f,21.17f,t);
        float3 horizonQ=float3(rd.x,rd.z,rd.y)*float3(11.f,22.f,7.f)+float3(.062f*t,.037f*t,16.7f);
        float highFog=fbm(vol,horizonQ+.87f*turbulence(vol,horizonQ*.59f),6,.581f);
        float altitude=rd.z+.036f*overcast-.038f*highFog+.014f*scud;
        float openingX=rd.x-.043f*highFog+.061f*sky;
        float moon=g((openingX+.238f)/.206f);
        float bankTop=altitude+.069f*openingX;
        float stratum=ss(.298f,.35f,bankTop-.023f*rolling);
        float heavy=ss(-.121f,.243f,openingX);
        float silver=g((bankTop-.327f+.023f*upper)/.041f)*g((openingX+.291f)/.267f);
        float brightRim=g((altitude-.418f+.16f*openingX)/.054f);
        float skyLevel=.588f-.082f*stratum-.062f*heavy+.044f*highFog+.057f*overcast;
        skyLevel+=moon*(.097f+.057f*stratum+.051f*brightRim)+.11f*silver;
        skyLevel-=.093f*g((altitude-.292f-.068f*openingX)/.069f)*ss(-.018f,.347f,openingX);
        skyLevel+=.057f*g((altitude-.369f)/.04f)*ss(-.14f,.07f,openingX);
        float3 alt=skyLevel*float3(.93f,.989f,1.028f)+float3(.085f,.053f,.013f)*moon;
        float thunder=ss(.401f,.439f,altitude-.077f*openingX);
        float rain=ss(-.008f,.117f,openingX)*ss(.617f,.391f,openingX);
        float tier=bankTop-.314f-.11f*openingX-.029f*scud;
        float thumb=ss(-.271f,-.527f,openingX);
        float clearDay=g((openingX+.278f)/.188f);
        float streaks=g((altitude-.088f+.026f*openingX-.016f*scud)/.01f);
        streaks+=g((altitude-.13f+.01f*scud-.01f*highFog)/.0077f);
        alt-=float3(.074f,.069f,.064f)*thunder*(.47f+rain);
        alt+=float3(.127f,.114f,.093f)*clearDay*g((tier+.051f)/.023f);
        alt-=.091f*g((tier+.065f+.091f*openingX)/.046f)*thumb;
        alt+=.042f*g((altitude-.184f-.271f*openingX)/.097f)*rain;
        alt+=float3(.179f,.152f,.118f)*streaks*thumb;
        alt+=float3(.047f,.041f,.036f)*g((altitude-.49f+.152f*openingX+.019f*scud)/.041f);
        layer=mix(layer,alt,opening);
        float weight=ss(14.f,17.f,t)*ss(29.f,26.f,t)*ss(-.11f,.03f,rd.z);
        color=mix(color,layer,.79f*weight);
        float horizonLight=ss(19.08f,20.78f,t)*ss(26.37f,24.49f,t);
        float west=ss(-.014f,-.366f,rd.x);
        float rimBand=rd.z-.071f-.0047f*highFog-.012f*scud+.0037f*rd.x-.0011f*rolls;
        float breakLine=rd.z-.11f+.0077f*base-.0071f*upper-.016f*rd.x+.012f*rolls;
        float warm=(g(rimBand/.0047f)+.711f*g(breakLine/.0041f))*west;
        float faint=g((rimBand+.017f)/.0041f)*ss(-.169f,-.391f,rd.x);
        float hood=rd.z-.287f+.022f*scud-.017f*highFog;
        float pop=g((rd.x+.34f)/.17f)*g((hood-.032f+.061f*openingX)/.026f);
        float3 bright=float3(.641f,.666f,.679f)+.056f*upper+.024f*rolling+.023f*overcast;
        bright+=.061f*g((rd.x+.37f)/.21f)+.129f*pop+.041f*g((rd.z-.201f-.137f*rd.x)/.036f);
        bright-=.127f*ss(.06f,.237f,rd.z)+.041f*ss(.021f,.431f,rd.x);
        bright-=.098f*g((hood+.037f)/.056f)*ss(-.641f,-.271f,rd.x);
        bright+=.117f*g((hood-.053f-.127f*rd.x)/.043f)*ss(-.227f,.096f,rd.x);
        bright+=float3(.169f,.141f,.094f)*warm+.097f*faint;
        bright+=float3(.023f,.001f,-.018f)*ss(.121f,-.434f,rd.x)*ss(.201f,.048f,rd.z);
        bright+=.036f*g((rd.z-.304f+.21f*rd.x)/.046f)*west;
        float d1=rd.z-.189f-.037f*overcast-.049f*highFog-.041f*rolling;
        float d2=rd.z-.286f-.031f*base-.035f*scud;
        float topDeck=ss(-.039f,.033f,d1);
        float mood=ss(-.1f,.14f,rd.x);
        float darkRing=g((d2+.057f*rd.x)/.039f);
        float amberA=g((rd.x+.247f)/.211f);
        float lift=ss(21.22f,22.01f,t)*ss(22.66f,22.04f,t);
        float facingEast=ss(21.63f,22.74f,t)*ss(25.17f,23.99f,t);
        float westLight=ss(.13f,-.16f,rd.x);
        float upperEdge=ss(.083f,.001f,abs(d2+.011f));
        float lantern=ss(.02f,.23f,rd.z)*ss(-.091f,-.437f,rd.x);
        float ledgeGlow=g((rd.z-.166f+.014f*overcast-.014f*rolling)/.041f);
        bright+=.073f*lift*westLight*topDeck;
        bright-=.064f*facingEast*ss(-.317f,.181f,rd.x);
        bright-=.058f*mood*topDeck*(.313f+.77f*upperEdge);
        bright+=.116f*darkRing*amberA;
        bright+=.096f*ledgeGlow*amberA*ss(22.61f,21.74f,t);
        bright-=.047f*facingEast*ss(.025f,.114f,rd.z);
        bright+=.051f*topDeck*highFog+.029f*base+.047f*rolls;
        bright+=.021f*lantern*ss(.217f,.384f,rd.z);
        bright+=.047f*ss(19.41f,21.91f,t)*g((rd.z-.32f-.077f*rd.x)/.053f)*westLight;
        float glow=ss(-.377f,-.176f,rd.x)*ss(.371f,.07f,rd.x);
        float trough=ss(.044f,.159f,rd.z+.021f*rolls);
        bright+=.112f*facingEast*glow*trough;
        float rollingDeck=ss(.192f,.26f,rd.z+.029f*scud);
        float cloudBreak=ss(-.198f,.113f,.49f*scud+.51f*upper+.47f*base);
        float gap21=ss(20.51f,21.28f,t)*ss(22.63f,21.85f,t);
        bright-=.074f*gap21*westLight*rollingDeck;
        bright-=.044f*gap21*west*ss(.216f,.056f,rd.z);
        bright+=.051f*west*ss(21.46f,22.12f,t)*ss(.219f,.096f,rd.z);
        bright+=.044f*(cloudBreak-.48f)+.028f*ss(.041f,.23f,rd.z)*scud;
        bright+=float3(.089f,.079f,.061f)*west*g((rd.z-.1011f+.0046f*base-.011f*rolls)/.0131f);
        bright+=.081f*ss(.241f,.48f,rd.x)*ss(.1f,.22f,rd.z);
        bright+=.03f*ss(-.051f,-.179f,rd.x)*ss(.181f,.03f,rd.z)*scud;
        color=mix(color,bright,.781f*horizonLight*ss(-.051f,.056f,rd.z));
    }
    return color;
}
// Broken sun and fill on the cylindrical wall, with steep light falloff
// where the galleries overhead shield the exposed liner.
inline float3 liningLight(float3 color,float3 p,float t,Volume vol){
    float depth=-p.z,radius=length(p.xy);
    float shell=ss(743.f,904.f,radius)*ss(2354.f,2039.f,depth);
    if(shell<.001f)return color;
    float angle=atan2(p.x,p.y)*180.f/PI;
    float3 q=float3(17.4533f*angle,depth,radius);
    float grain=fbm(vol,q*float3(.064f,.071f,.088f),4,.671f);
    float stain=fbm(vol,q*float3(.014f,.0041f,.033f),5,.633f);
    float roof=ss(623.f,60.f,depth);
    float plunge=ss(28.f,33.41f,t);
    float tilt=ss(38.3f,45.5f,t);
    float sun=upperSun(angle,depth);
    float mantle=ss(458.f,864.f,depth)*ss(1669.f,1284.f,depth);
    float3 lit=color*(1.f+.097f*grain+.074f*stain);
    lit+=float3(.025,.029,.034)*plunge*(.71f+.46f*mantle);
    lit+=float3(.016,.017,.021)*ss(54.f,91.f,angle)*ss(142.f,117.f,angle);
    lit+=float3(.019,.021,.024)*mantle*g((angle+2.f)/40.f)*(.58f+.59f*stain);
    lit+=ss(-39.f,-77.f,angle)*ss(-146.f,-109.f,angle)*(.008f+.039f*tilt*roof)*float3(.85,.95,.99);
    lit+=sun*(.023f+.043f*roof+.034f*stain);
    lit+=float3(.088,.09,.094)*tilt*ss(11.f,44.f,angle)*ss(78.f,38.f,angle)*ss(829.f,659.f,depth);
    lit+=float3(.051,.061,.066)*tilt*ss(112.f,7.f,depth);
    lit*=1.f-.093f*ss(29.f,52.f,angle)*ss(73.f,58.f,angle)*ss(625.f,1057.f,depth);
    float upperMorning=ss(27.3f,29.71f,t)*ss(33.24f,31.57f,t);
    float edge=ss(12.f,31.f,angle)*ss(60.f,42.f,angle);
    float openings=ss(219.f,540.f,depth)*ss(994.f,741.f,depth);
    lit+=.017f*edge*ss(970.f,420.f,depth);
    lit+=.018f*ss(1.f,51.f,depth)*ss(757.f,496.f,depth)*ss(51.f,3.f,abs(angle))*(1.f-.5f*upperMorning);
    lit-=.029f*g((angle-57.f)/12.3f)*ss(571.f,825.f,depth)*ss(1519.f,1282.f,depth);
    lit-=.026f*ss(42.f,56.f,angle)*ss(92.f,74.f,angle)*ss(31.f,37.31f,t)*ss(45.8f,43.24f,t)*openings;
    lit+=.019f*ss(37.f,47.f,t)*ss(25.f,63.f,angle)*ss(170.f,120.f,angle)*ss(838.f,426.f,depth);
    lit-=.051f*ss(39.f,45.4f,t)*ss(-32.f,-62.f,angle)*ss(119.f,49.f,depth);
    lit+=.012f*ss(436.f,802.f,depth)*ss(1662.f,1201.f,depth)*ss(-43.f,-12.f,angle)*ss(23.f,-1.f,angle)*ss(34.f,37.f,t);
    float morning=ss(26.1f,29.7f,t)*ss(34.4f,32.1f,t);
    float west=ss(-42.f,-68.f,angle)*ss(-142.f,-109.f,angle);
    float floor=ss(54.f,99.f,depth)*ss(1583.f,1077.f,depth);
    lit-=float3(.024,.026,.027)*west*floor*ss(23.8f,29.f,t);
    lit+=.034f*g(angle/17.f)*morning*ss(481.f,296.f,depth);
    lit-=.017f*g((angle-36.f)/21.f)*ss(460.f,221.f,depth);
    lit-=.029f*ss(30.81f,34.6f,t)*ss(42.3f,37.67f,t)*ss(47.f,21.f,angle)*ss(-74.f,-52.f,angle)*floor;
    lit+=.024f*tilt*ss(47.f,69.f,angle)*ss(141.f,102.f,angle)*ss(1134.f,1496.f,depth);
    float dusk=ss(28.5f,32.8f,t);
    float tin=ss(49.f,80.f,angle)*ss(158.f,113.f,angle)*ss(261.f,512.f,depth);
    lit-=tin*ss(1357.f,992.f,depth)*.033f*dusk;
    lit+=tin*ss(1244.f,1672.f,depth)*.056f*(.33f+.62f*tilt);
    lit=mix(lit,float3(dot(lit,float3(.229,.668,.103))),tin*.54f);
    float supply=ss(460.f,811.f,depth)*ss(1725.f,1292.f,depth);
    float right=ss(63.f,79.f,angle)*ss(136.f,117.f,angle);
    lit+=supply*right*float3(.042,.038,.034)*ss(32.f,37.f,t)*ss(46.f,42.f,t);
    lit+=.017f*edge*ss(1.f,34.f,depth)*ss(910.f,219.f,depth);
    lit+=.016f*ss(33.f,60.f,angle)*ss(83.f,59.f,angle)*ss(29.f,33.f,t)*ss(44.f,36.1f,t)*ss(874.f,619.f,depth);
    float gantry=ss(-37.f,-54.f,angle)*ss(-162.f,-128.f,angle);
    float lower=ss(1728.f,1159.f,depth)*ss(244.f,590.f,depth);
    lit+=.042f*gantry*lower*(.61f+grain*.391f+stain*.64f)*ss(33.23f,38.48f,t);
    lit-=.027f*ss(732.f,968.f,radius)*ss(894.f,1361.f,depth)*ss(1.f,29.f,angle)*ss(61.f,42.f,angle);
    float back=ss(31.5f,36.7f,t);
    float under=ss(1261.f,991.f,depth)*ss(329.f,664.f,depth);
    float shaft=ss(-56.f,-77.f,angle)*ss(-151.f,-117.f,angle);
    float glint=ss(.195f,.5f,lit.g);
    lit*=1.f-.401f*glint*gantry*ss(479.f,1052.f,depth)*back;
    lit+=shaft*under*(.039f+.037f*stain)*back;
    lit+=.022f*shaft*ss(1439.f,952.f,depth)*ss(37.9f,35.33f,t)*ss(29.5f,33.4f,t);
    lit-=.016f*ss(37.7f,41.47f,t)*ss(-35.f,-49.f,angle)*ss(-63.f,-51.f,angle)*ss(760.f,1296.f,depth);
    float lip=ss(1041.f,1239.f,depth)*ss(2114.f,1645.f,depth);
    float border=ss(16.f,41.f,angle)*ss(61.2f,53.f,angle);
    lit+=border*lip*back*(.047f+.031f*stain+.033f*grain);
    lit+=.019f*ss(7.f,21.f,angle)*ss(37.f,28.f,angle)*ss(1060.f,674.f,depth)*back;
    float recess=ss(41.f,49.f,angle)*ss(60.f,53.f,angle);
    lit*=1.f-.218f*recess*ss(1100.f,819.f,depth)*back;
    float slant=ss(61.f,68.f,angle)*ss(1201.f,881.f,depth)*ss(134.f,115.f,angle);
    lit+=slant*(.018f+.036f*g((angle-67.f)/9.f)+.052f*ss(93.f,116.f,angle))*ss(31.f,35.f,t)*ss(46.1f,42.42f,t);
    float curve=ss(42.74f,47.11f,t)*ss(50.94f,49.02f,t);
    lit*=1.f-.191f*curve*ss(32.f,53.f,angle)*ss(142.f,117.f,angle)*ss(937.f,517.f,depth)*ss(38.f,131.f,depth);
    lit+=.107f*curve*ss(54.f,66.f,angle)*ss(155.f,111.f,angle)*ss(96.f,6.f,depth);
    lit+=float3(-.009,.002,-.007)*back;
    float face=ss(49.f,65.f,angle)*ss(128.f,99.f,angle);
    float deck=ss(523.f,837.f,depth)*ss(1332.f,1056.f,depth);
    float platform=ss(66.f,75.f,angle)*ss(98.f,87.f,angle);
    lit+=.051f*face*ss(902.f,603.f,depth)*ss(119.f,311.f,depth)*back;
    lit-=.044f*deck*platform*back;
    lit+=.045f*ss(60.f,49.f,angle)*ss(31.f,46.f,angle)*ss(858.f,671.f,depth)*back;
    lit+=.023f*ss(29.f,41.f,angle)*ss(78.f,62.f,angle)*ss(861.f,1296.f,depth)*back;
    lit-=.022f*ss(-91.f,-119.f,angle)*ss(-149.f,-116.f,angle)*ss(1473.f,1174.f,depth)*back;
    lit-=.012f*ss(354.f,631.f,depth)*ss(1453.f,1217.f,depth)*g((angle+60.f)/14.f)*back;
    // Frosted metal clips the brightest glints into a broader shoulder.
    float openDeck=ss(40.f,59.f,angle)*ss(142.f,121.f,angle);
    lit-=.429f*openDeck*max(lit-.581f,0.f)*back;
    float eastLift=g((angle-81.f)/11.6f);
    lit+=back*(.065f*eastLift+.046f*g((angle-64.f)/6.f))*ss(1033.f,1198.f,depth)*ss(1589.f,1442.f,depth);
    lit+=.039f*eastLift*ss(951.f,698.f,depth)*ss(377.f,536.f,depth)*back;
    lit-=.035f*ss(46.f,52.f,angle)*ss(67.f,57.f,angle)*ss(1204.f,969.f,depth)*ss(605.f,790.f,depth)*back;
    lit+=.026f*ss(14.f,31.f,angle)*ss(42.f,37.f,angle)*ss(1169.f,987.f,depth)*ss(535.f,843.f,depth)*back;
    lit-=.022f*ss(-90.f,-102.f,angle)*ss(-148.f,-122.f,angle)*ss(254.f,594.f,depth)*back;
    lit-=.019f*ss(39.9f,43.5f,t)*ss(873.f,553.f,depth)*g((angle-64.f)/11.8f);
    lit-=.014f*g((angle+3.f)/6.2f)*ss(957.f,1204.f,depth)*ss(1677.f,1446.f,depth)*back;
    lit+=.015f*g((angle+39.f)/25.f)*ss(1259.f,947.f,depth)*ss(470.f,902.f,depth)*back;
    float serviceDoor=g((angle-27.27f)/2.21f)*g((depth-960.f)/55.f);
    lit-=.563f*serviceDoor*max(0.f,lit-.203f);
    if(t>46.f){
        float3 daylightWall=lit;
        float pull=ss(46.31f,49.06f,t);
        float edge=ss(584.f,103.f,depth);
        float3 plate=metal::floor((q+float3(11,17,3))*float3(.037,.028,.058));
        float ribs=hash(plate.xy+plate.z*13.3f);
        float pack=hash(metal::floor(float2((q.x+.411f*q.y)*.017f,q.y*.0097f)));
        float louvres=ss(.48f,.38f,seam((q.x-4.f)/11.f));
        float shaft=ss(.061f,.741f,sun);
        float weight=ss(46.3f,48.38f,t);
        float facing=ss(-111.f,-65.f,angle)*ss(62.f,31.f,angle);
        float gap=ss(.237f,.134f,ribs)*(1.f-.41f*louvres);
        float cage=ss(.795f,.155f,pack)*ss(.317f,.853f,ribs);
        float cut=clamp(.18f*stain+.071f*grain+.09f*(pack-.52f)+.149f*(ribs-.51f),-.143f,.149f);
        lit+=weight*(cut-.027f*gap+.016f*cage)*(.69f+.437f*shaft);
        lit*=1.f-.127f*weight*gap*(.42f+.58f*shaft);
        float paint=hash(plate.xy+float2(8.49,76.01));
        float lamp=ss(.943f,.972f,paint)*ss(.14f,.072f,seam(q.y/34.27f))*ss(.19f,.064f,seam((q.x+8.3f)/25.7f));
        lit+=weight*float3(.853,.901,.956)*lamp*(.81f+.61f*ribs);
        lit+=weight*.023f*shaft*edge*ss(62.f,93.f,angle)*ss(19.f,161.f,angle);
        lit-=pull*((.026f+.024f*edge)*(1.f-.68f*shaft)+.022f*facing);
        lit-=pull*.016f*ss(12.f,108.f,angle)*ss(151.f,111.f,angle)*ss(131.f,411.f,depth);
        lit+=weight*.036f*ss(154.f,74.f,depth)*ss(21.f,73.f,angle)*ss(151.f,136.f,angle);
        lit=mix(daylightWall,lit,.239f+.086f*shaft+.089f*pull);
        float excavation=ss(878.f,1147.f,depth+81.f*grain+56.f*stain)*ss(1914.f,1582.f,depth);
        float side=ss(57.f,27.f,angle)*ss(-159.f,-118.f,angle);
        float underDeck=ss(127.f,344.f,depth)*ss(1531.f,1208.f,depth);
        float3 hollow=float3(.071,.11,.129)+.044f*grain+.03f*stain;
        lit=mix(lit,hollow,weight*side*excavation*.527f);
        lit+=.026f*underDeck*weight*ss(14.f,67.f,angle)*ss(96.f,63.f,angle);
        lit+=weight*.316f*lamp;
        lit+=.091f*weight*ss(36.f,19.f,depth)*ss(64.f,148.f,angle);
        lit+=.013f*ss(87.f,417.f,depth)*g((angle-21.f)/13.f)*weight;
    }
    return mix(color,lit,shell*ss(22.39f,26.13f,t));
}
// Prefix integrals over horizontal slices. Foreground geometry samples its own depth.
inline float4 wellParticle(float3 p,float t,float stepSize,Volume vol){
    float z=-p.z;
    float3 w=(p+float3(6.8f*(t-35.f),-2.f*t,7.3f*t))*float3(.0041,.00385,.0045);
    float3 curl=turbulence(vol,w*1.15f);
    float mist=fbm(vol,w+.291f*curl,5,.593f);
    float cloudlet=fbm(vol,w*3.41f+curl,4,.587f);
    mist+=.34f*cloudlet;
    float cloud=ss(-.209f,.321f,mist);
    float plume=ss(.04f,.47f,mist+.23f*snoise(vol,w*.59f+3.f));
    float wall=ss(539.f,945.f,length(p.xy));
    float depth=z+251.f*mist+132.f*cloudlet;
    float bank=ss(994.f,1660.f,depth);
    float west=ss(-124.f,-563.f,p.x)*ss(-1004.f,-694.f,p.x);
    float inlet=ss(581.f,277.f,p.y+126.f*mist)*ss(-721.f,-428.f,p.y);
    float deck=ss(544.f,266.f,p.y+181.f*mist)*ss(-933.f,-728.f,p.y);
    float shadow=ss(243.f,593.f,p.y+107.f*mist);
    float north=g((p.x+84.f-.26f*(p.y-687.f))/(126.f+45.f*mist))*ss(177.f,645.f,p.y);
    float steam=west*ss(574.f,1180.f,depth)*inlet;
    float duct=ss(-551.f,-918.f,p.x)*ss(634.f,354.f,p.y)*ss(-721.f,-255.f,p.y);
    float twilight=ss(34.87f,44.f,t);
    float density=.000034f+.00039f*plume*wall*ss(935.f,1210.f,z);
    density+=bank*(.00154f+.0064f*cloud)+.0049f*ss(1681.f,1997.f,z);
    density+=steam*(.00151f+.0031f*cloud);
    density+=duct*ss(902.f,1320.f,depth)*(.00071f+.0025f*plume);
    density+=north*ss(926.f,1539.f,depth)*(.00095f+.00127f*cloud);
    density*=1.f-.34f*shadow*(1.f-.77f*north);
    float gap=ss(-512.f,-893.f,p.x)*ss(1314.f,962.f,z);
    float lift=ss(-201.f,381.f,p.y)*ss(-430.f,-734.f,p.x)*ss(1702.f,1237.f,z);
    density*=1.f-.701f*max(gap,lift);
    density*=1.f-.67f*ss(474.f,766.f,p.y)*ss(2028.f,1348.f,z);
    float light=.117f+.075f*mist+.054f*ss(863.f,1561.f,z)+.043f*cloud;
    light+=.014f*twilight+.039f*deck+.021f*ss(186.f,465.f,p.x)*inlet;
    light-=.079f*shadow+.025f*ss(-271.f,-594.f,p.x);
    light+=.162f*north+.021f*west*inlet+.031f*duct;
    light+=.052f*ss(-411.f,-884.f,p.x)*ss(749.f,309.f,p.y)*ss(1871.f,929.f,z);
    light-=.015f*g((p.x+280.f)/193.f)*ss(116.f,-112.f,p.y);
    float inside=ss(-775.f,-347.f,p.x)*ss(814.f,453.f,p.x);
    light+=inside*(.0135f+.044f*ss(211.f,-629.f,p.y)+.018f*ss(402.f,723.f,p.y));
    light-=.023f*ss(496.f,641.f,p.y)*(1.f-north)*ss(-189.f,160.f,p.x);
    light+=.097f*ss(-523.f,-794.f,p.x)*g((p.y-342.f)/148.f);
    light+=.037f*g((p.x+317.f)/87.f)*g((p.y-628.f)/292.f);
    light+=.021f*g((p.x-410.f)/134.f)*ss(301.f,531.f,p.y);
    light+=.014f*ss(35.f,-365.f,p.y)*ss(55.f,279.f,p.x);
    light-=.029f*g((p.x+631.f)/131.f)*ss(-208.f,-601.f,p.y);
    light-=.022f*ss(281.f,-37.f,p.y)*ss(-679.f,-911.f,p.x)*ss(-218.f,-537.f,p.y);
    light-=.035f*g((p.x-569.f)/181.f)*ss(79.f,-273.f,p.y);
    light+=.013f*g((p.x-424.f)/71.f)*g((p.y+627.f)/194.f);
    light+=.031f*g((p.x+687.f)/262.f)*g((p.y-177.f)/379.f);
    light+=.027f*g((p.x-346.f)/174.f)*ss(284.f,-128.f,p.y);
    light+=.018f*g((p.x+369.f)/179.f)*ss(-119.f,-451.f,p.y);
    light+=.029f*ss(-691.f,-917.f,p.x)*ss(652.f,374.f,p.y);
    light-=.022f*g((p.x-166.f)/157.f)*g((p.y-239.f)/251.f);
    light-=.014f*g((p.x-6.f)/273.f)*ss(391.f,810.f,p.y);
    light+=.012f*ss(-421.f,-853.f,p.x)*ss(784.f,1122.f,z)*ss(433.f,222.f,p.y);
    light-=.019f*ss(-498.f,-731.f,p.x)*ss(363.f,131.f,p.y)*ss(-562.f,-313.f,p.y);
    light+=.018f*g((p.x-320.f)/317.f)*g((p.y-413.f)/201.f);
    light-=.017f*g((p.x+359.f)/267.f)*g((p.y-706.f)/221.f);
    light+=.009f*g((p.x+237.f)/126.f)*g((p.y+377.f)/270.f);
    float3 albedo=light*mix(float3(.814,.977,1.045),float3(.835,.974,1.013),ss(297.f,758.f,p.x));
    // A shelf of wind-blown snow is side-lit by the break in the eastern workshops.
    float rift=fbm(vol,w*6.731f+.37f*curl,3,.69f);
    float u=p.x+56.f*mist+56.f*cloudlet+25.f*rift;
    float v=p.y+81.f*mist+72.f*cloudlet;
    float shelf=ss(491.f,289.f,v)*ss(-766.f,-433.f,v)*ss(649.f,881.f,u);
    float arm=g((u-773.f)/113.f)*g((v-229.f)/138.f);
    float east=shelf*ss(1228.f,1532.f,depth);
    density+=east*(.0041f+.0144f*plume)+.0019f*arm*cloud*bank;
    density*=1.f-.72f*ss(561.f,851.f,p.x)*ss(1615.f,1229.f,z);
    float reach=ss(1771.f,1442.f,z);
    float flare=east*(.146f+.081f*cloud+.047f*reach)+arm*.066f*ss(1001.f,1387.f,z);
    flare+= .123f*ss(758.f,851.f,p.x)*ss(353.f,78.f,p.y)*ss(812.f,1167.f,depth);
    albedo+=(flare+.048f*ss(714.f,862.f,p.x)*ss(-139.f,-341.f,p.y)*reach)*float3(.976,.994,1);
    if(z>748.f){
        float3 sun=float3(-.843,-.196,1);
        float3 adv=w+.291f*curl+sun*.185f;
        float slope=fbm(vol,adv,4,.593f)+.34f*fbm(vol,adv*3.41f+curl,3,.611f);
        float occlusion=cloud*.61f+.39f*ss(-.18f,.31f,slope);
        float side=ss(374.f,806.f,p.x)*ss(514.f,227.f,p.y)*ss(-741.f,-253.f,p.y);
        float definition=clamp(1.46f*(mist-slope)+.51f*rift,-1.f,1.f);
        float shading=.043f*definition+.005f+(.137f*definition-.037f*occlusion-.019f)*side;
        shading-=.021f*ss(-342.f,-871.f,p.x)*ss(-287.f,313.f,p.y);
        albedo+=float3(.904,.975,1)*shading*ss(879.f,1253.f,z);
        density*=max(.08f,1.f+(.63f*side+.34f)*rift);
    }
    float leave=ss(45.8f,48.91f,t);
    density*=1.f-leave*(.81f*north+.191f*shadow*(1.f-north)+.21f*ss(-307.f,-693.f,p.x));
    float glare=ss(-541.f,-762.f,p.x)*ss(238.f,-17.f,p.y)*ss(-541.f,-272.f,p.y)*ss(1021.f,1717.f,z);
    albedo+=leave*(.031f*glare-.023f*north+.021f*mist)*float3(.847f,.949f,1.f);
    return float4(albedo,1.f-exp(-density*stepSize));
}
kernel void wellVolume(texture3d<float,access::write> dst [[texture(0)]],Volume vol [[texture(1)]],
        constant Frame& f [[buffer(0)]],uint2 id [[thread_position_in_grid]]){
    float2 uv=(float2(id)+.5f)/float2(dst.get_width(),dst.get_height());
    ViewRay r=ray(uv*float2(960,504),f);
    int slices=dst.get_depth()-1;
    float4 value=float4(0,0,0,1);
    dst.write(value,uint3(id,0));
    float slope=1.f/max(.01f,-r.d.z);
    float stride=2025.f*slope/float(slices);
    float3 start=r.o+r.d*((r.o.z+315.f)*slope);
    bool open=r.d.z<-.01f && length(r.o.xy+r.d.xy*(r.o.z*slope))<1015.f;
    for(int j=0;j<slices;j++){
        float3 p=start+r.d*((float(j)+.5f)*stride);
        if(open && value.w>.002f && dot(p.xy,p.xy)<1030225.f){
            float4 cell=wellParticle(p,f.screen.z,stride,vol);
            value.xyz+=cell.xyz*(cell.w*value.w);
            value.w*=1.f-cell.w;
        }
        dst.write(value,uint3(id,j+1));
    }
}
inline float3 fogColumn(float3 color,float depth,Volume mist,float2 uv){
    float q=saturate((depth-315.f)/2025.f);
    float z=(q*float(mist.get_depth()-1)+.5f)/float(mist.get_depth());
    float4 v=mist.sample(linearClamp,float3(uv,z));
    return color*v.w+v.rgb;
}
// Surveyed work lamps. The three numbers after each position distinguish the
// bare bulb, diffusion in drifting ice crystals, and the downward work beam.
struct GalleryLight {
    float azimuth,r,h;
    float core,haze,cone;
};
constant GalleryLight workLights[]={
    {-7.85,965,335,.58,1.21,.27}, {-20.4,984,482,.67,.24,0},
    {-63.19,997,518,1.01,.53,.21},{14.07,936,205,.62,.41,0},
    {30.35,974,374,.14,.14,0},{-42.52,989,731,1.26,.58,.22},
    {-41.17,949,819,.89,1.25,.18},{-23.76,952,648,.79,.91,.24},
    {-23.86,932,747,.66,.33,.25},{-11.33,982,869,.69,.26,.1},
    {-5.79,994,785,.69,.21,0},{-5.83,974,953,.56,.31,.08},
    {-1.84,1030,1070,.72,.67,.88},{-1.13,1019,1022,.77,.71,.24},
    {3.56,998,1133,.54,.31,.12},{8.86,946,908,.82,.36,.1},
    {10.69,967,779,.79,.65,.12},{20.40,944,653,.86,.34,.11},
    {26.89,952,975,.322,.562,.13},{28.61,989,863,.77,.16,0},
    {-32.51,947,1050,.49,.37,.16},{-31.84,969,1536,.56,.23,.13},
    {-8.01,992,1728,.43,.16,.15},{-2.22,1009,1482,.59,.23,.36},
    {-.08,985,1661,.61,1.51,1.36},{-8.09,1009,1854,.76,.79,.49},
    {-5.58,984,1858,.56,.63,.38},{-.24,1047,1932,.41,.48,.23},
    {14.36,979,1500,.57,.19,.09},{31.21,967,1622,.69,.35,.15},
    {-60.05,1005,1379,1.62,1.43,.51},{-63.86,892,1303,.67,.48,.39},
    {-59.87,1006,1508,.72,.63,.86},{-99.23,912,1022,.95,1.12,1.22},
    {-86.85,940,1150,.39,.43,1.04},{-83.79,955,1173,.41,.48,.96},
    {-72.58,977,1432,.78,.86,1.17},{-77.10,965,1425,.44,.56,.81},
    {-74.77,959,1519,.51,.43,.89},{-81.95,936,1013,.64,.38,.1},
    {-95.74,931,658,.279,.19,.07},{-119.62,963,1568,.871,.91,1.17},
    {-128.0,936,1386,.95,.96,1.33},{-108.61,934,647,.42,.29,.15},
    {-24.1,917,728,.48,.48,.07},{26.12,974,936,.47,.81,.33},
    {-1.f,1029,2620,.33,.17,0},{-32.f,1025,2455,.37,.14,0},
    {27.1,980,2748,.47,.14,0},{57.4,954,1910,.51,.29,.32},
    {-48.6,1006,2358,.61,.44,.61},{25.2,980,2700,.34,.08,.13},
    {42.8,981,2418,.23,.066,.063},{-54.41,986,2087,.286,.231,.51},
    {-119.12,1018,1354,1.18,.77,.38},{-120.09,938,947,.46,.17,.07},
    {-124.2,930,717,.71,.29,.31},{-109.31,980,828,1.03,.75,.42},
    {-110.25,963,852,.42,.28,.29},{-96.33,927,624,.82,.41,.09},
    {-114.81,955,1429,.56,.36,.53},{-99.54,936,1233,.31,.14,.19},
    {-137.38,929,1706,.52,.21,.32},{-137.03,956,1801,.66,.28,.14},
    {138.36,950,2085,.59,.32,.11},{135.96,933,1445,.61,.19,.08},
    {-77.35,946,999,.79,.49,.16},{-72.11,952,1068,.53,.22,.34},
    {-76.74,996,1486,.28,.22,.32},{-72.03,957,1512,.37,.33,.51},
    {-69.02,971,701,.261,.12,.03},{-60.66,948,1269,.44,.206,.153},
    {-60.51,973,1397,.63,.33,.39},{-62.21,950,1553,.39,.29,.29},
    {-104.14,908,787,.21,.17,.1},{-98.51,942,984,.56,.19,.18},
    {-4.32,999,1329,.41,.29,.26},{2.92,1014,1754,.57,.23,.11},
    {46.16,951,1368,.83,.52,.67},{48.98,970,1496,.62,.383,.4},
    {-47.55,1004,1666,1.01,.49,1.26},{-59.95,905,1424,.36,.28,.16},
    {147.89,941,1969,.39,.84,1.62},{-150.96,947,1623,.84,.91,1.58},
    {-140.3,932,1695,.33,.26,.29},{-130.71,949,1056,.66,.45,.22}
};
inline float3 lampMist(ViewRay ray,float limit,float t,Volume vol){
    float3 result=0;
    for(uint j=0;j<sizeof(workLights)/sizeof(workLights[0]);j++){
        GalleryLight s=workLights[j];
        float a=s.azimuth*(PI/180.f);
        float3 n=float3(sin(a),cos(a),0);
        float3 delta=n*s.r-float3(0,0,s.h)-ray.o;
        float d=dot(ray.d,delta);
        if(d>limit+177.f||d<0.f)continue;
        float3 offset=d*ray.d-delta;
        float r2=dot(offset,offset);
        if(r2>41896.f)continue;
        float visibility=ss(limit+128.f,limit+8.f,d);
        if(j==79)visibility=ss(limit+133.f,limit+51.f,d);
        float haze=ss(2041.f,1862.f,s.h)*s.haze;
        float glint=.664f*exp(-r2/11.92f)*s.core;
        float halo=(.186f*exp(-r2/86.f)+.096f*exp(-r2/449.f)+.021f*exp(-r2/1911.f))*haze;
        float turn=hash1(float(j)+54.28f)-.5f;
        float3 dir=-(.473f+.418f*turn)*n+float3(-n.y,n.x,0)*(.383f*turn)+float3(0,0,-.87);
        float3 proj=dir-dot(dir,ray.d)*ray.d;
        float v=clamp(dot(offset,proj)/max(.01f,dot(proj,proj)),0.f,240.f);
        float3 off=offset-proj*v;
        float beam=.167f*s.cone*ss(0.f,16.f,v)*exp(-v*(.011f+.006f*turn)-dot(off,off)/sq(10.3f+(.338f+.131f*turn)*v));
        if(beam>.001f)beam*=.96f+.83f*fbm(vol,(delta+off+dir*v+float3(t,3.f*t,4.f*t))*.02f,3);
        if(s.azimuth< -54.f && s.h>730.f){ glint*=.666f;halo*=.522f;beam*=.662f; }
        if(j==30){
            float3 across=float3(n.y,-n.x,0);
            for(float sign=-1.f;sign<1.2f;sign+=2.f){
                float3 dv=sign*4.1f*across;
                for(float side=-1.f;side<1.2f;side+=2.f){
                    float3 wire=dv+float3(0,0,4.3f*side);
                    float3 diff=wire-dot(wire,ray.d)*ray.d-offset;
                    glint+=.214f*exp(-dot(diff,diff)/10.81f);
                }
            }
            halo+=.056f*exp(-r2/129.f);
        }
        float3 tint=j==18||j==30||j==0||j==16||j==62?float3(1.057,.936,.776):float3(.928,.991,1.f);
        float vanish=ss(47.82f,44.49f,t)*ss(25.1f,28.61f,t);
        if(s.h>1240.f)vanish*=1.f-.19f*ss(39.f,43.58f,t);
        if(abs(s.azimuth)>113.f)vanish=ss(49.17f,46.6f,t)*ss(32.f,37.26f,t);
        if(j==30)vanish=ss(33.07f,33.72f,t)*ss(46.94f,46.02f,t);
        if(t>45.f){
            float pullback=ss(45.25f,47.13f,t)*ss(51.73f,48.98f,t);
            float ring=ss(47.f,49.09f,t)*ss(51.f,49.96f,t);
            float lit=s.azimuth> -110.f && s.azimuth<38.f?.614f:.311f;
            float group=ss(625.f,941.f,s.h)*ss(2022.f,1749.f,s.h);
            vanish=max(vanish,pullback*(lit+.313f*group)+.104f*ring);
            if(j==30)vanish*=1.f-.39f*pullback;
            if(j==24||j==5||j==18||j==11||j==33)vanish+=.287f*pullback;
        }
        result+=tint*visibility*vanish*(glint+halo+beam);
    }
    return result;
}
inline float3 spindrift(float3 col,ViewRay r,float hit,constant Frame& f,Volume vol,Volume wind,float2 uv){
    float t=f.screen.z;
    float fade=ss(18.f,20.2f,t)*ss(35.f,34.15f,t);
    if(fade<.001f||r.d.z>=.132f)return col;
    float first=dustInterval(r).x;
    if(hit<=first)return col;
    float4 cloud=dustAt(wind,r,uv,hit);
    float trans=cloud.w;
    float3 veil=cloud.xyz;
    float3 mist=col*trans+veil;
    mist=mix(mist,col,.45f*ss(23.77f,22.31f,t)*ss(-.08f,-.45f,r.d.x));
    mist-=float3(.013,.024,.027)*ss(101.f,43.f,r.o.z+hit*r.d.z)*ss(29.42f,28.4f,t)*ss(830.f,1701.f,hit);
    float3 stop=workDust(r.o+r.d*hit);
    float inner=ss(-1151.f,-1031.f,stop.y)*ss(-457.f,-931.f,stop.y);
    float groundShadow=ss(29.97f,27.89f,t)*ss(39.f,14.f,stop.z);
    mist-=float3(.09,.102,.107)*inner*groundShadow;
    mist-=float3(.041,.048,.052)*ss(-1467.f,-1376.f,stop.y)*ss(-1151.f,-1226.f,stop.y)*ss(53.f,17.f,stop.z)*ss(27.6f,25.1f,t);
    mist+=float3(.017,.022,.031)*ss(-1411.f,-1337.f,stop.y)*ss(-1087.f,-1181.f,stop.y)*g((t-27.64f)/.67f);
    // Limit the grazing reflection to the portion of the shelf in sunlight.
    float deck=ss(-1493.f,-1367.f,stop.y)*ss(-911.f,-1012.f,stop.y)*ss(59.f,14.f,stop.z);
    float sun=ss(-41.f,214.f,stop.x);
    mist+=float3(.073,.072,.069)*deck*sun*ss(23.03f,24.11f,t)*ss(27.04f,25.7f,t);
    mist-=float3(.031,.032,.043)*deck*ss(11.f,-137.f,stop.x)*ss(26.3f,25.f,t);
    float rimwater=ss(25.67f,27.14f,t)*ss(30.34f,29.47f,t)*ss(983.f,1006.f,length(stop.xy))*ss(1051.f,1013.f,length(stop.xy));
    mist=mix(mist,float3(.264,.307,.343),rimwater*.514f*ss(-854.f,-929.f,stop.y));
    float working=ss(-1382.f,-1453.f,stop.y)*ss(-1577.f,-1493.f,stop.y);
    float rear=ss(-1281.f,-1192.f,stop.y)*ss(-1094.f,-1137.f,stop.y);
    float halo=ss(28.51f,27.46f,t)*ss(22.41f,24.13f,t);
    mist+=float3(.015,.023,.026)*working*ss(11.f,40.f,stop.z);
    mist-=float3(.026,.027,.027)*halo*rear*ss(6.1f,16.f,stop.z);
    mist-=float3(.021,.021,.017)*ss(22.6f,24.46f,t)*ss(28.1f,26.36f,t)*ss(49.f,12.f,stop.z)*ss(-1462.f,-1304.f,stop.y)*ss(-873.f,-1081.f,stop.y);
    mist-=float3(.021,.024,.027)*ss(52.f,7.f,stop.z)*ss(22.29f,24.03f,t)*ss(26.7f,26.12f,t)*ss(-1426.f,-1500.f,stop.y);
    mist+=float3(.025,.029,.034)*ss(26.47f,27.31f,t)*ss(28.92f,28.12f,t)*g((stop.y+1011.f)/39.f);
    mist-=float3(.039,.042,.044)*ss(29.31f,30.1f,t)*ss(32.01f,31.15f,t)*ss(8.f,-113.f,stop.x)*ss(-1312.f,-1153.f,stop.y)*ss(27.f,3.f,stop.z);
    float interior=ss(29.13f,29.73f,t)*ss(32.35f,31.38f,t)*ss(-1174.f,-1095.f,stop.y)*ss(-955.f,-995.f,stop.y);
    float windage=fbm(vol,stop*float3(.043f,.098f,.071f)+19.f,5,.59f);
    mist+=interior*ss(-37.f,142.f,stop.x)*(.024f+.033f*windage);
    float dustLine=ss(21.53f,22.38f,t)*ss(28.21f,24.13f,t);
    float lowBed=ss(6.f,-138.f,stop.x)*ss(-1561.f,-1396.f,stop.y)*ss(32.f,11.f,stop.z);
    mist+=float3(.034,.043,.051)*dustLine*lowBed;
    float cutter=ss(21.13f,21.99f,t)*ss(25.76f,24.43f,t);
    float machine=ss(-1652.f,-1581.f,stop.y)*ss(-1261.f,-1361.f,stop.y)*ss(-154.f,-87.f,stop.x)*ss(66.f,-3.f,stop.x);
    float spire=machine*ss(24.f,56.f,stop.z)*ss(174.f,103.f,stop.z);
    mist-=float3(.022,.019,.017)*cutter*spire;
    mist+=float3(.039f,.032f,.027f)*cutter*ss(.143f,.42f,r.d.x)*ss(.09f,-.09f,r.d.z)*ss(-.37f,-.103f,r.d.z)*ss(780.f,1387.f,hit);
    mist-=.029f*cutter*ss(-.05f,.16f,r.d.x)*ss(.54f,.24f,r.d.x)*ss(-.08f,-.21f,r.d.z)*ss(11.f,46.f,hit)*ss(71.f,26.f,stop.z);
    mist-=.046f*cutter*g((r.d.x+.19f)/.19f)*ss(.091f,-.139f,r.d.z)*ss(174.f,281.f,hit);
    mist+=float3(.033f,.032f,.031f)*cutter*ss(.33f,.517f,r.d.x)*ss(.124f,-.059f,r.d.z);
    float wing=ss(-.041f,-.29f,r.d.x);
    float clearRim=ss(21.37f,22.44f,t)*ss(26.01f,24.23f,t);
    float snowLine=ss(-.151f,-.227f,r.d.z)*ss(-.511f,-.346f,r.d.z);
    float close=ss(94.f,197.f,hit);
    mist+=clearRim*wing*float3(.037f,.043f,.053f)*ss(.006f,-.063f,r.d.z)*ss(-.249f,-.14f,r.d.z)*close;
    mist-=clearRim*wing*.081f*snowLine*ss(-.29f,-.54f,r.d.x)*ss(23.41f,22.61f,t)*close;
    float valley=ss(22.91f,23.51f,t)*ss(26.86f,25.16f,t);
    float morning=ss(-.18f,-.354f,r.d.z)*ss(-.053f,-.26f,r.d.x);
    mist+=.031f*valley*morning*close;
    mist-=.035f*valley*close*ss(.051f,.411f,r.d.x)*ss(.1f,-.087f,r.d.z);
    mist+=.014f*valley*ss(.061f,.181f,r.d.z)*ss(-.063f,-.417f,r.d.x);
    float plumeTime=ss(24.26f,25.51f,t)*ss(29.36f,28.47f,t);
    float icyRoad=ss(-1481.f,-1374.f,stop.y)*ss(-1153.f,-1270.f,stop.y)*ss(46.f,11.f,stop.z);
    mist+=plumeTime*(.006f*ss(141.f,-77.f,stop.x)-.015f*ss(67.f,151.f,stop.x))*icyRoad;
    float wash=ss(-1532.f,-1427.f,stop.y)*ss(-948.f,-1042.f,stop.y)*ss(149.f,321.f,hit);
    mist+=.011f*wash*ss(24.1f,25.1f,t)*ss(27.31f,26.1f,t);
    float ridgeReflect=ss(151.f,271.f,stop.x)*ss(-1181.f,-1071.f,stop.y)*ss(-901.f,-989.f,stop.y);
    mist+=.104f*ridgeReflect*ss(25.61f,26.67f,t)*ss(29.43f,28.3f,t);
    mist-=.032f*ss(23.88f,23.34f,t)*ss(-.049f,-.21f,r.d.x)*ss(-.34f,-.07f,r.d.z);
    float east=ss(14.f,118.f,stop.x)*ss(-1416.f,-1476.f,stop.y)*ss(-1569.f,-1502.f,stop.y);
    mist+=.107f*east*ss(42.f,21.f,stop.z)*ss(27.12f,26.34f,t)*ss(23.5f,24.6f,t);
    mist-=.034f*ss(-83.f,-149.f,stop.x)*ss(26.83f,25.26f,t)*ss(24.1f,24.9f,t)*ss(-1724.f,-1490.f,stop.y)*ss(-1103.f,-1241.f,stop.y);
    float lip=ss(-1547.f,-1591.f,stop.y)*ss(-36.f,-12.f,stop.x);
    mist-=.084f*ss(-1564.f,-1606.f,stop.y)*ss(74.f,24.f,stop.z)*ss(-74.f,-117.f,stop.x);
    mist=mix(mist,col,lip*.327f*ss(-19.f,12.f,stop.x));
    mist-=.048f*ss(-39.f,-75.f,stop.x)*ss(-1431.f,-1544.f,stop.y)*ss(26.12f,25.2f,t);
    float kr=ss(-1504.f,-1544.f,stop.y)*ss(54.f,83.f,stop.x);
    mist=mix(mist,col,kr*.336f);
    float banks=ss(-1533.f,-1562.f,stop.y);
    float sliver=ss(-97.f,-119.f,stop.x)*ss(-1563.f,-1622.f,stop.y)*.55f;
    mist=mix(mist,float3(.517f,.544f,.561f),banks*(.12f+.146f*ss(48.f,141.f,stop.x)));
    mist+=sliver*float3(.111f,.121f,.128f);
    float rearGlow=ss(-1483.f,-1411.f,stop.y)*ss(-379.f,-891.f,stop.y);
    float leftBank=ss(-41.f,-81.f,stop.x)*ss(-169.f,-104.f,stop.x);
    mist+=float3(.013f,.015f,.021f)*rearGlow*ss(84.f,41.f,stop.z)*ss(26.3f,24.19f,t);
    mist-=.051f*leftBank*ss(26.22f,25.3f,t)*ss(-1551.f,-1514.f,stop.y)*ss(-1462.f,-1483.f,stop.y)*ss(31.f,16.f,stop.z);
    float rightTrail=ss(32.f,94.f,stop.x)*ss(-1352.f,-1459.f,stop.y)*ss(-1566.f,-1503.f,stop.y);
    mist+=float3(.076,.081,.082)*rightTrail*g((t-25.92f)/.86f)*ss(34.f,17.f,stop.z);
    float shadowAir=ss(21.84f,22.56f,t)*ss(26.63f,25.1f,t);
    mist=mix(mist,col*trans+veil,shadowAir*(1.f-sqrt(trans))*.953f);
    float berth=ss(-31.f,-77.f,stop.x)*ss(-1673.f,-1583.f,stop.y)*ss(-1532.f,-1574.f,stop.y);
    mist+=float3(.029f,.031f,.032f)*berth*shadowAir;
    float3 facePoint=r.o+hit*r.d;
    float outerShelf=ss(-1531.f,-1585.f,facePoint.y)*ss(-1702.f,-1651.f,facePoint.y);
    float bank=ss(23.f,6.f,facePoint.x)*ss(-1597.f,-1624.f,facePoint.y);
    float3 flank=float3(.248f,.286f,.318f)+.122f*windage+(col-.258f)*.317f;
    mist=mix(mist,flank,bank*outerShelf*.834f);
    mist=mix(mist,float3(.296f,.326f,.36f)+.083f*windage,.256f*ss(-1533.f,-1562.f,facePoint.y)*ss(24.f,9.f,facePoint.x)*ss(178.f,164.f,facePoint.z));
    float bed=outerShelf*ss(41.f,19.f,facePoint.x)*ss(176.f,161.f,facePoint.z);
    float ash=ss(23.38f,24.9f,t)*ss(26.3f,25.14f,t);
    mist=mix(mist,float3(.344f,.386f,.418f)+.071f*windage,.447f*bed*ash);
    float roller=ss(-1563.f,-1588.f,facePoint.y)*ss(-1652.f,-1617.f,facePoint.y)*ss(2.f,22.f,facePoint.x)*ss(91.f,73.f,facePoint.x);
    mist=mix(mist,col*trans+veil,roller*.81f);
    float trench=ss(-1582.f,-1551.f,facePoint.y)*ss(-1433.f,-1489.f,facePoint.y)*ss(169.f,156.f,facePoint.z);
    mist-=.093f*trench*g((t-26.51f)/.683f)*ss(-24.f,43.f,facePoint.x);
    float eroded=ss(45.f,75.f,facePoint.x)*ss(-1574.f,-1626.f,facePoint.y)*ss(-1686.f,-1657.f,facePoint.y);
    mist=mix(mist,mist*.73f+float3(.095f,.11f,.129f)+windage*.093f,eroded);
    mist-=.023f*ss(-.107f,-.39f,r.d.x)*ss(-.29f,-.12f,r.d.z)*ss(.041f,-.114f,r.d.z)*ss(22.f,23.f,t)*ss(27.21f,25.2f,t);
    float localWind=ss(22.01f,23.21f,t)*ss(27.67f,26.61f,t);
    float bankA=ss(-1544.f,-1581.f,facePoint.y)*ss(-1654.f,-1604.f,facePoint.y)*ss(189.f,164.f,facePoint.z);
    float rimDust=ss(24.83f,25.62f,t)*g((facePoint.x-13.f)/24.f);
    mist+=localWind*bankA*(.009f+.034f*rimDust);
    float innerLine=ss(-1408.f,-1423.f,facePoint.y)*ss(-1497.f,-1461.f,facePoint.y);
    float counter=ss(27.1f,28.11f,t)*ss(30.51f,29.82f,t);
    mist=mix(mist,col*trans+veil,innerLine*counter*.66f);
    float inward=ss(-1511.f,-1463.f,facePoint.y)*ss(-1377.f,-1392.f,facePoint.y);
    mist-=inward*(.018f+.027f*ss(-1391.f,-1441.f,facePoint.y))*ss(23.8f,25.1f,t)*ss(28.07f,26.41f,t);
    float boomLight=ss(24.42f,25.12f,t)*ss(27.59f,26.53f,t)*ss(-1501.f,-1463.f,facePoint.y)*ss(-924.f,-965.f,facePoint.y);
    mist+=.056f*boomLight*ss(91.f,151.f,facePoint.z)*ss(161.f,147.f,facePoint.z);
    float farRun=ss(-1353.f,-1264.f,facePoint.y)*ss(-897.f,-1004.f,facePoint.y);
    mist-=farRun*.063f*g((t-29.54f)/.793f)*ss(171.f,-43.f,facePoint.x);
    float eastShoulder=ss(149.f,291.f,facePoint.x)*ss(-1214.f,-1117.f,facePoint.y)*ss(-674.f,-841.f,facePoint.y);
    float shoulderFog=ss(26.1f,28.24f,t)*ss(30.81f,29.45f,t);
    mist=mix(mist,float3(.402,.44,.458)+.046f*windage,.661f*shoulderFog*eastShoulder);
    float innerPad=ss(-1301.f,-1243.f,facePoint.y)*ss(-1181.f,-1223.f,facePoint.y);
    mist-=float3(.046f,.05f,.056f)*innerPad*g((t-29.99f)/1.01f);
    float floe=g((facePoint.y+1302.1f-.061f*facePoint.x)/38.6f)*ss(28.45f,29.49f,t)*ss(32.03f,31.3f,t);
    float windDrift=ss(-29.f,121.f,facePoint.x+26.f*windage);
    mist+=floe*(.021f+.057f*windDrift)*(.46f+.69f*windage)*ss(29.03f,30.33f,t);
    float cone=ss(-1497.f,-1411.f,facePoint.y)*ss(-1288.f,-1344.f,facePoint.y);
    float farLobe=ss(28.09f,28.74f,t)*ss(30.41f,29.83f,t);
    mist+=cone*farLobe*(.035f+.125f*windage)*ss(43.f,-51.f,facePoint.x)*ss(139.f,121.f,facePoint.z);
    float under=ss(-1261.f,-1144.f,facePoint.y)*ss(-902.f,-950.f,facePoint.y);
    float mid=ss(29.42f,30.72f,t)*ss(32.08f,31.19f,t);
    float bias=ss(145.f,74.f,facePoint.x)*ss(-71.f,-7.f,facePoint.x);
    mist+=under*mid*(.049f+.016f*bias)*ss(1041.f,1062.f,length(facePoint.xy))*ss(1197.f,1111.f,length(facePoint.xy));
    mist-=under*mid*(.097f*bias+.047f)*ss(1111.f,1196.f,length(facePoint.xy));
    float high=ss(-1384.f,-1353.f,facePoint.y)*ss(-792.f,-903.f,facePoint.y)*ss(30.84f,32.f,t)*ss(35.f,34.1f,t);
    mist=mix(mist,mist*.926f+float3(.015,.024,.031),high);
    float ring=length(facePoint.xy);
    mist+=high*.047f*ss(1107.f,1123.f,ring)*ss(1171.f,1142.f,ring)*ss(-62.f,77.f,facePoint.x);
    mist-=high*.043f*ss(16.f,-106.f,facePoint.x)*ss(1211.f,1121.f,ring);
    float mantle=ss(27.1f,28.34f,t)*ss(30.42f,29.46f,t)*ss(-1196.f,-1130.f,facePoint.y)*ss(-793.f,-911.f,facePoint.y);
    float3 bounced=float3(.326f,.381f,.41f)+ss(.014f,.429f,r.d.x)*.089f+.056f*windage;
    mist=mix(mist,bounced,mantle*.446f*trans);
    float dustSheet=ss(26.81f,28.04f,t)*ss(31.41f,29.87f,t)*ss(.081f,.48f,r.d.x);
    mist=mix(mist,col*trans+veil,(1.f-trans)*dustSheet*.961f);
    float transfer=ss(-1364.f,-1317.f,facePoint.y)*ss(-1114.f,-1211.f,facePoint.y)*ss(30.06f,30.84f,t)*ss(33.21f,32.f,t);
    mist=mix(mist,col*trans+veil,transfer*.793f);
    float yardFog=ss(-1516.f,-1443.f,facePoint.y)*ss(-1256.f,-1376.f,facePoint.y);
    float roadMist=g((facePoint.y+1391.f+.03f*facePoint.x)/42.f)*ss(111.f,28.f,facePoint.x);
    float roadSky=ss(27.87f,28.69f,t)*ss(30.33f,29.61f,t);
    mist+=yardFog*roadSky*(.027f+.036f*roadMist);
    float ridgeCast=g((facePoint.y+1345.f-.027f*facePoint.x)/29.7f);
    mist=mix(mist,col*trans+veil,ridgeCast*ss(30.91f,30.21f,t)*ss(29.24f,29.89f,t)*.771f);
    float plateau=ss(29.73f,30.36f,t)*ss(31.91f,31.08f,t);
    float above=ss(-1345.f,-1328.f,facePoint.y)*ss(-1207.f,-1256.f,facePoint.y);
    mist+=above*plateau*ss(18.f,116.f,facePoint.x)*.041f;
    float clean=ss(-1291.f,-1265.f,facePoint.y)*ss(-1214.f,-1236.f,facePoint.y);
    float flash=ss(30.11f,30.67f,t)*ss(32.11f,31.54f,t);
    mist+=clean*(.028f-.022f*ss(-47.f,22.f,facePoint.x))*flash;
    float grading=ss(-1231.f,-1186.f,facePoint.y)*ss(-1011.f,-1119.f,facePoint.y)*ss(31.61f,32.32f,t);
    mist+=.021f*grading*ss(-81.f,49.f,facePoint.x);
    mist-=.028f*g((t-29.32f)/.731f)*ss(72.f,24.f,facePoint.x)*ss(-1371.f,-1405.f,facePoint.y);
    float cut=ss(-1471.f,-1435.f,facePoint.y)*ss(-1355.f,-1417.f,facePoint.y)*ss(65.f,103.f,facePoint.x);
    mist-=cut*.026f*g((t-29.57f)/.44f);
    float laneShade=ss(33.46f,32.19f,t)*ss(31.13f,31.91f,t)*ss(-1179.f,-1114.f,facePoint.y)*ss(-889.f,-1011.f,facePoint.y);
    mist+=laneShade*(.031f*ss(34.f,-91.f,facePoint.x)-.021f*ss(-44.f,52.f,facePoint.x));
    float tip=ss(-1551.f,-1581.f,facePoint.y)*ss(-1637.f,-1602.f,facePoint.y);
    mist-=.028f*tip*g((t-26.81f)/.91f)*ss(176.f,186.f,facePoint.z);
    return mix(col,mist,fade);
}
kernel void landscape(Target dst [[texture(0)]],Volume vol [[texture(1)]], Image geometry [[texture(2)]], Image field [[texture(3)]], Depth depth [[texture(4)]], Image cliff [[texture(5)]], Volume drift [[texture(6)]], Volume wind [[texture(7)]], Depth linerShadow [[texture(8)]], Volume mist [[texture(9)]], Volume clouds [[texture(10)]], Volume stratusVol [[texture(11)]], constant Frame& f [[buffer(0)]],uint2 id [[thread_position_in_grid]]){
    float2 pix=pixel(id,f);
    ViewRay r=ray(pix,f);
    float t=f.screen.z;
    float4 mesh=geometry.read(id);
    ViewRay summitRay=approachRay(pix,f);
    if(t<25.8f){
        float nearest=mesh.a>0.f?mesh.a:5700.f,bluff;
        if(traceSlope(summitRay,cliff,nearest,bluff)){
            float3 hill=rockFace(summitRay.o+bluff*summitRay.d,summitRay,bluff,cliff,vol,depth,f);
            hill=mountainWind(hill,summitRay,bluff,vol,drift,pix/float2(960,504),f);
            dst.write(float4(hill,bluff),id);return;
        }
    }
    // Infinity and the distant ridge keep the lens of the approaching dolly.
    float skyBlend=ss(27.77f,24.55f,t)*ss(18.48f,20.57f,t);
    ViewRay ridgeRay={mix(r.o,summitRay.o+float3(0,5.06,23.67),skyBlend),normalize(mix(r.d,summitRay.d,skyBlend))};
    float3 color=skyLight(ridgeRay.d,t,vol);
    float plane=r.o.z/max(.0001f,-r.d.z);
    float3 p=r.o+plane*r.d;
    float hit=r.o.z>0.f?plane:10000.f;
    if(r.o.z>0.f){
        if(t>18.1f&&t<35.f)edgeRelief(r,field,hit);
        if(r.d.z<0.f && hit==plane && length(p.xy)<1000.f){
            color=wall(r,plane,t,f,vol,hit);
            if(mesh.a>0.f && mesh.a<hit && mesh.a>=plane){
                hit=mesh.a;
                color=mesh.rgb;
            }
            float sunSide=ss(438.f,902.f,r.o.x+r.d.x*hit)*ss(24.f,30.f,t);
            color*=mix(float3(1),float3(1.05,1.008,.978),sunSide);
            float skyBounce=ss(26.3f,29.61f,t)*ss(38.5f,30.1f,t);
            color+=(1.f-sunSide)*skyBounce*float3(.015,.018,.022)*ss(146.f,473.f,hit-plane);
            float3 intersection=r.o+hit*r.d;
            color*=1.f-(.22f+.214f*ss(989.f,914.f,length(intersection.xy)))*shadowInWell(linerShadow,intersection);
            color=liningLight(color,intersection,t,vol);
            if(t>=22.01f && intersection.z< -315.f)color=fogColumn(color,-intersection.z,mist,pix/float2(960,504));
            if(t>25.1f&&t<51.75f)color+=lampMist(r,hit,t,vol);
            if(mesh.a>0.f && abs(mesh.a-hit)<.1f && length(intersection.xy)<781.f)color=mix(color,mesh.rgb,.337f);
            color*=1.f-.12f*ss(45.f,49.f,t)*ss(481.f,835.f,p.x);
            color*=1.f-.041f*ss(30.f,34.f,t)*ss(49.f,46.f,t)*ss(389.f,891.f,r.o.x+r.d.x*hit);
            float rising=ss(46.11f,48.07f,t)*ss(51.14f,49.98f,t);
            float zenith=g((p.x-148.f)/836.f)*ss(-512.f,71.f,p.y);
            color-=float3(.019,.023,.027)*rising*zenith;
            float bounce=g((p.x-728.f)/197.f)*g((p.y+497.f)/418.f);
            color+=.064f*bounce*ss(48.12f,49.43f,t)*ss(51.81f,50.13f,t);
            float density=f.weather.x*min(1.f,hit/2531.f);
            color=mix(color,float3(.81,.922,1)*f.weather.y,density);
            if(t>45.83f){
                float down=ss(45.83f,47.44f,t);
                float rising=ss(47.45f,49.53f,t);
                float3 priorColumn=color;
                float rad=length(p.xy);
                float nearSouth=ss(-107.f,-516.f,p.y);
                float sunbreak=ss(154.f,493.f,p.x);
                float belt=ss(384.f,774.f,rad);
                float upper=ss(831.f,970.f,rad);
                float low=ss(729.f,375.f,rad);
                float steel=ss(-837.f,-158.f,intersection.z);
                float lowHaze=ss(49.66f,51.53f,t);
                float split=ss(173.f,-64.f,p.x);
                float ash=fbm(vol,float3(p.xy*.009f,31.07f+.021f*(t-49.f)),5,.631f);
                color+=low*down*(.026f*g((t-47.17f)/1.43f)+.023f*lowHaze);
                color+=low*down*mix(float3(.009,.005,.01),float3(.026,.027,.036),sunbreak)*ss(-219.f,101.f,p.y);
                color-=nearSouth*(.039f+.023f*sunbreak)*down*ss(267.f,531.f,rad)*ss(50.51f,49.52f,t);
                color+=down*float3(.016,.019,.021)*belt*ss(.133f,.498f,ash);
                color-=.022f*down*g((p.x-514.f)/179.f)*g((p.y+197.f)/411.f)*ss(50.f,48.69f,t);
                color+=.021f*down*g((p.x+606.f)/153.f)*g((p.y+101.f)/285.f)*ss(50.31f,49.43f,t);
                color-=rising*.028f*upper*ss(26.f,561.f,p.y)*lowHaze;
                color-=.019f*rising*split*steel*ss(-734.f,-212.f,p.y);
                color+=down*upper*.059f*sunbreak*ss(49.91f,48.47f,t);
                color+=float3(-.006f,.001f,.009f)*down*belt;
                float overcast=ss(46.69f,48.91f,t);
                float peak=ss(.06f,.394f,ash);
                color=mix(priorColumn,color,.189f+.337f*overcast);
                color-=down*ss(185.f,579.f,rad)*ss(733.f,452.f,rad)*nearSouth*.026f;
                color+=down*ss(729.f,925.f,rad)*.03f*ss(242.f,854.f,p.x)*ss(-301.f,-634.f,p.y);
                color-=down*ss(685.f,362.f,rad)*ss(-121.f,-388.f,p.y)*.019f;
                color-=.016f*ss(46.64f,48.47f,t)*belt*ss(612.f,907.f,p.y);
                color+=.019f*down*low*ss(-216.f,190.f,p.y)*(1.f-.37f*overcast);
                color-=down*low*.022f*ss(68.f,-361.f,p.y);
                color+=.032f*down*ss(411.f,654.f,rad)*ss(833.f,685.f,rad)*ss(-178.f,-551.f,p.x)*peak;
            }
        } else {
            if(r.d.z<0.f){
                float3 ground=r.o+r.d*hit;
                if(t>45.f && length(ground.xy)>1029.f){
                    float pattern=fbm(vol,float3(ground.xy*.00143f,52.1f),6,.559f);
                    color=float3(.26,.316,.361)+.11f*pattern;
                }else color=site(ground,t,vol,field)*(1.f-.269f*meshShadow(depth,ground,f));
                float edge=ss(30.1f,31.82f,t)*ss(35.f,34.f,t);
                float tire=fbm(vol,ground*float3(.033,.089,.011),5,.607f);
                float worn=ss(-.16f,.29f,tire+.13f*ground.x/94.f);
                color+=edge*float3(.084,.083,.091)*worn*ss(1141.f,1082.f,length(ground.xy));
            }
            if(ridgeRay.d.z>-.13f&&t<36.f && length(p.xy)>1363.f)color=mix(color,skyLight(ridgeRay.d,t,vol),ss(-.125f,-.003f,ridgeRay.d.z));
            if(t<32.f && r.d.z<0.f && hit==plane){
                float shoulder=ss(-838.f,-637.f,p.y)*ss(967.f,1016.f,length(p.xy))*ss(28.f,26.f,t);
                float powder=fbm(vol,p*float3(.013f,.026f,.036f),5,.58f);
                float bounced=ss(-.117f,.247f,r.d.x);
                float3 chalk=float3(.372f,.428f,.457f)+.132f*powder+.186f*bounced;
                color=mix(color,chalk,shoulder*.949f);
            }
            float altitude=ridgeRay.o.z/max(.0001f,-ridgeRay.d.z);
            if((t<34.f||t>45.f) && hit==plane && traceRange(ridgeRay,field,altitude,hit,t>44.8f)){
                float3 q=ridgeRay.o+ridgeRay.d*hit;
                color=shadeRange(field,vol,q,ridgeRay.d,t);
                float haze=1.f-exp(-max(0.f,hit-885.f)*.000137f);
                if(t<34.f){
                    float west=ss(-.036f,-.271f,r.d.x);
                    float veil=ss(19.71f,21.8f,t)*ss(27.69f,25.31f,t);
                    float bend=fbm(vol,q*float3(.016f,.017f,.042f),5,.59f);
                    float ridgeShadow=ss(.038f,-.041f,r.d.z);
                    color=mix(color,color*(1.f-.45f*ridgeShadow)+.096f+.174f*bend,west*veil*.53f);
                    float horizon=ss(17.f,20.f,t)*ss(28.f,24.f,t);
                    float warm=ss(-.071f,-.28f,r.d.x)*horizon;
                    color=mix(color,float3(.581f,.626f,.661f),haze+.19f*horizon+.074f*warm);
                    color-=float3(.043,.057,.061)*horizon+.039f*warm;
                    float farMountain=ss(20.52f,22.41f,t)*ss(29.61f,27.57f,t);
                    color=mix(color,float3(.491,.557,.594)+.051f*r.d.x,farMountain*.19f);
                    color-=float3(.043,.041,.043)*ss(.072f,-.31f,r.d.x)*farMountain;
                    color+=float3(.031,.04,.051)*ss(.33f,.53f,r.d.x)*farMountain;
                    float white=fbm(vol,q*.006f,6,.67f);
                    float ridge=ss(-.46f,-.169f,r.d.x)*ss(.17f,-.07f,r.d.x);
                    color+=farMountain*ss(.04f,-.246f,r.d.x)*(.121f*white+.161f*ss(.23f,.46f,white)+.037f*ridge);
                    float ridgeGlow=ss(-.036f,.061f,r.d.z);
                    color+=west*veil*(.069f*ridgeGlow+.069f*bend+.037f*ss(.083f,.28f,bend));
                    float floorGlow=ss(.076f,-.056f,r.d.z);
                    float caps=ss(-.274f,.181f,bend+.37f*white);
                    float wallSnow=ss(-.26f,.221f,white+.71f*bend);
                    float3 westernRange=float3(.298,.351,.401)+.06f*bend+.082f*white+.125f*wallSnow+.084f*caps-.049f*floorGlow;
                    float iceVeins=fbm(vol,q*float3(.053f,.041f,.053f)+1.42f*white,5,.631f);
                    float splitRidge=ss(.041f,.327f,iceVeins+.749f*white+.36f*bend);
                    westernRange+=.086f*iceVeins+.112f*splitRidge;
                    westernRange+=.036f*ridgeGlow+.047f*floorGlow;
                    westernRange=mix(westernRange,float3(.349,.391,.438),.45f);
                    float band=ss(94.f,213.f,q.z);
                    float farCrest=ss(862.f,1391.f,q.y-.29f*(q.x+1425.f));
                    float fissure=fbm(vol,q*float3(.117f,.058f,.131f)+iceVeins,5,.592f);
                    float shelf=ss(-.246f,.067f,.48f*white+.69f*iceVeins+.63f*bend+.571f*fissure);
                    westernRange+=.049f*band+.064f*fissure+.08f*shelf-.094f*(1.f-band);
                    westernRange+=.029f*ss(121.f,257.f,q.z);
                    
                    westernRange+=.066f*iceVeins+.032f*ss(-.23f,.137f,iceVeins);
                    float3 hazeBlue=float3(.379f,.427f,.472f);
                    westernRange=mix(westernRange,hazeBlue,.361f);
                    westernRange=mix(westernRange,float3(.562f,.581f,.599f)+.03f*white+.028f*bend,.994f*farCrest);
                    color=mix(color,westernRange,west*veil*(.774f+.211f*floorGlow));
                    color-=.028f*veil*ss(.013f,.113f,r.d.x)*ss(-.13f,.04f,r.d.z);
                    float eastLight=ss(.091f,.327f,r.d.x)*veil*ss(24.3f,22.41f,t);
                    float charcoal=ss(-.213f,.031f,iceVeins+.36f*white+.39f*bend+.413f*fissure);
                    color+=eastLight*(.061f*charcoal+.032f*iceVeins+.025f*fissure+.017f*ss(98.f,33.f,q.z));
                    color-=.027f*ss(.13f,.39f,r.d.x)*ss(22.81f,23.51f,t)*ss(28.f,26.f,t);
                    color+=float3(.044f,.047f,.051f)*west*ss(21.71f,22.38f,t)*ss(27.78f,25.44f,t)*ss(93.f,176.f,q.z)*ss(1161.f,641.f,q.y);
                    color+=float3(.049f,.043f,.039f)*west*ss(21.92f,22.71f,t)*ss(27.61f,25.74f,t)*ss(105.f,31.f,q.z);
                }
            }
        }
        if(mesh.a>0.f && mesh.a<hit && (r.o.z+mesh.a*r.d.z)>.01f){
            hit=mesh.a;
            color=mesh.rgb;
            float fog=(1.f-exp(-.000542f*max(0.f,hit-95.f)))*(1.f-.83f*ss(44.f,47.4f,t));
            color=mix(color,float3(.394,.458,.488),fog);
        }
    }
    if(r.o.z<=0.f && mesh.a>0.f){hit=mesh.a;color=mesh.rgb;}
    if(t>18.f&&t<35.f)color=spindrift(color,r,hit,f,vol,wind,pix/float2(960,504));

    if(t>21.f&&t<29.f && mesh.a>0.f && abs(hit-mesh.a)<.1f){
        float3 place=workDust(r.o+hit*r.d);
        float farVehicle=ss(21.f,23.11f,t)*ss(29.f,26.8f,t)*ss(-1432.f,-1287.f,place.y)*ss(-961.f,-1047.f,place.y);
        float backlight=ss(3.f,19.f,place.z);
        color=mix(color,float3(.357,.409,.45),farVehicle*(.092f+.041f*backlight));
    }
    if(t>45.f){
        color+=float3(.004f,.008f,.009f)*ss(44.f,47.f,t)*ss(1026.f,650.f,length(p.xy));
        float collar=ss(46.4f,49.54f,t)*ss(51.86f,50.4f,t);
        float apron=ss(990.f,1018.f,length(p.xy))*ss(1179.f,1038.f,length(p.xy));
        float north=ss(191.f,914.f,p.y);
        float west=ss(536.f,257.f,p.x);
        color-=collar*apron*(.032f+.115f*north)*west;
        color+=collar*apron*.051f*ss(453.f,736.f,p.x);
        color=crossCloud(color,r,hit,pix,f,vol,clouds,stratusVol);
        float lit=ss(46.5f,48.7f,t)*ss(52.67f,50.32f,t);
        color+=lit*(.009f*g((pix.x-116.f)/192.f)*ss(931.f,1582.f,length(p.xy))-.024f*g((pix.x-899.f)/134.f));
    }
    color=mix(color,float3(.286,.339,.376),.21f*ss(146.f,223.f,hit)*ss(629.f,438.f,hit)*ss(24.86f,23.1f,t)*ss(21.1f,22.81f,t)*ss(87.f,112.f,r.o.z+r.d.z*hit));
    float farField=ss(916.f,1400.f,hit)*ss(24.27f,25.17f,t)*ss(29.87f,28.74f,t);
    color+=farField*float3(.027f,.026f,.024f)*(.16f+ss(.216f,.531f,r.d.x)+.721f*ss(-.14f,-.4f,r.d.x));
    color-=.016f*g((t-26.31f)/.81f)*ss(.16f,-.213f,r.d.x)*ss(191.f,71.f,hit);
    color-=.013f*ss(22.47f,23.28f,t)*ss(25.76f,24.89f,t)*ss(-.107f,-.34f,r.d.z);
    float pitContrast=ss(31.f,35.f,t)*ss(49.f,47.f,t);
    color+=pitContrast*(color-.241f)*.162f;
    color-=float3(.017,.019,.018)*pitContrast*ss(892.f,1211.f,hit);
    color-=float3(.006,.007,.007)*ss(31.8f,34.81f,t)*ss(47.31f,44.7f,t)*ss(37.f,-1150.f,r.d.z*hit+r.o.z);
    color+=float3(.013,.012,.011)*ss(34.8f,35.8f,t)*ss(43.21f,40.17f,t)*ss(-.16f,-.52f,r.d.x);
    color+=float3(.001,.001,.003)*g((t-34.84f)/.646f);
    color+=ss(30.43f,32.16f,t)*ss(34.81f,33.12f,t)*(color-.271f)*.114f;
    color-=float3(.017,.019,.021)*ss(30.72f,31.18f,t)*ss(32.19f,31.73f,t)*ss(.27f,.51f,r.d.x);
    color+=float3(.017,.018,.018)*g((t-26.031f)/.61f)*ss(.389f,-.044f,r.d.x);
    if(t>21.f && t<31.f){
        float3 surfacePoint=r.o+r.d*hit;
        float farBank=ss(21.f,22.26f,t)*ss(29.7f,26.27f,t)*ss(-881.f,-507.f,surfacePoint.y)*ss(47.f,-16.f,surfacePoint.z)*ss(-364.f,-151.f,surfacePoint.z);
        color+=float3(.008,.011,.026)*farBank*ss(.23f,-.29f,r.d.x);
        color-=.039f*ss(22.26f,23.51f,t)*ss(28.f,26.61f,t)*ss(-.09f,-.37f,r.d.x)*ss(51.f,419.f,hit);
        color+=.018f*ss(22.39f,23.61f,t)*ss(26.12f,25.17f,t)*ss(.021f,.28f,r.d.x)*ss(51.f,316.f,hit);
        color-=.032f*ss(22.27f,23.61f,t)*ss(25.91f,24.9f,t)*ss(-.4f,-.1f,r.d.x)*ss(.25f,-.14f,r.d.x)*ss(-.14f,-.42f,r.d.z);
    }
    if(t<25.5f){
        float3 obj=r.o+hit*r.d;
        float inFrontOfStation=ss(19.9f,21.f,t)*ss(23.71f,22.14f,t)*ss(-1671.f,-1614.f,obj.y)*ss(-1465.f,-1549.f,obj.y);
        color=mix(color,float3(.474f,.516f,.548f),inFrontOfStation*(.22f+.267f*ss(22.1f,20.9f,t)));
        float approachHit=hit*(1.f+1.386f*ss(20.46f,21.67f,t)*ss(76.f,111.f,hit)*ss(1371.f,451.f,hit));
        color=mountainWind(color,summitRay,approachHit,vol,drift,pix/float2(960,504),f);
    }
    float glint=ss(20.f,22.f,t)*ss(32.4f,30.f,t);
    color+=float3(.023,.022,.018)*glint;
    color-=float3(.031,.029,.027)*g((t-26.f)/.87f)*ss(.6f,-.16f,r.d.x);
    color-=float3(.019,.019,.017)*g((t-23.76f)/1.41f)*ss(-.07f,-.31f,r.d.z)*ss(.47f,-.24f,r.d.x);
    color*=1.f-.059f*ss(26.54f,28.07f,t)*ss(34.f,32.f,t);
    float depthGrade=ss(26.1f,30.f,t)*ss(36.41f,33.88f,t);
    color+=depthGrade*((color-.267f)*.132f-ss(29.5f,32.5f,t)*.017f);
    float3 mile=r.o+hit*r.d;
    if(t>27.f && t<32.5f){
        float span=ss(27.01f,28.43f,t)*ss(32.5f,30.92f,t);
        float blade=ss(-325.f,-861.f,mile.y)*ss(-1269.f,-1171.f,mile.y)*ss(99.f,177.f,mile.x);
        color+=span*blade*.011f*ss(-1361.f,-1121.f,mile.y);
        float rolling=ss(172.f,106.f,mile.z)*ss(-1396.f,-1335.f,mile.y)*ss(-1172.f,-1211.f,mile.y);
        color-=.056f*rolling*g((t-29.51f)/.59f)*ss(39.f,124.f,mile.x);
        color+=.004f*rolling*g((t-30.89f)/.593f)*ss(105.f,-66.f,mile.x);
        float downLane=ss(-1249.f,-1207.f,mile.y)*ss(-1004.f,-1058.f,mile.y);
        color-=.036f*downLane*ss(28.79f,30.f,t)*ss(32.5f,32.f,t)*ss(-76.f,44.f,mile.x)*ss(141.f,93.f,mile.x);
    }
    float width=ss(22.01f,23.76f,t)*ss(28.24f,27.39f,t);
    float distanceFog=ss(-1437.f,-1346.f,mile.y)*ss(973.f,834.f,mile.y);
    float fogTint=ss(-37.f,-216.f,mile.x);
    color-=width*(.019f*fogTint+.004f)*distanceFog*ss(125.f,251.f,hit);
    float farIce=ss(22.11f,23.37f,t)*ss(30.11f,29.61f,t)*ss(1429.f,1961.f,hit)*ss(-71.f,-12.f,mile.z);
    color=mix(color,float3(.541f,.584f,.603f),farIce*.107f);
    float wallRise=ss(22.63f,24.39f,t)*ss(30.36f,29.82f,t)*ss(-129.f,-634.f,mile.x)*ss(1223.f,1677.f,hit)*ss(1.f,81.f,-mile.z);
    color+=.008f*wallRise;
    color-=.022f*ss(23.13f,24.23f,t)*ss(27.2f,25.44f,t)*ss(-1576.f,-1501.f,mile.y)*ss(-1136.f,-1329.f,mile.y)*ss(8.f,-39.f,mile.x);
    // Broad reflected fill on the top tiers and mist at the excavation floor.
    if(t>21.f && t<36.8f && mile.z<-.01f){
        float depth=-mile.z;
        float az=atan2(mile.x,mile.y)*57.29577951f;
        float rim=ss(22.1f,24.16f,t)*ss(34.2f,32.39f,t);
        float light=ss(6.f,37.f,az);
        float glare=ss(47.f,123.f,az);
        float under=g((depth-303.f)/246.f);
        float high=ss(164.f,61.f,depth)*ss(.01f,11.f,depth);
        float lane=ss(991.f,793.f,depth)*ss(13.f,32.f,az)*ss(71.f,37.f,az)*ss(.01f,12.f,depth);
        float wall=ss(26.f,28.39f,t)*ss(30.95f,29.81f,t);
        color+=rim*(.026f+.072f*light+.036f*glare)*high;
        color+=rim*(.034f+.029f*wall)*lane;
        color+=wall*(.012f*glare-.009f*ss(17.f,-81.f,az))*under;
        float terrace=ss(720.f,336.f,depth)*ss(46.f,111.f,depth);
        color-=.039f*terrace*g((t-29.26f)/1.18f)*ss(107.f,61.f,az)*ss(-84.f,-53.f,az);
        float pitside=ss(29.f,30.74f,t)*ss(34.2f,32.6f,t);
        float vein=ss(841.f,322.f,depth)*pitside;
        color+=vein*(.037f*ss(5.f,-58.f,az)-.043f*g((az-32.f)/23.f));
        color+=.015f*g((t-30.37f)/.61f)*ss(713.f,293.f,depth)*ss(7.f,-24.f,az);
        color-=.021f*g((t-32.39f)/.746f)*ss(719.f,319.f,depth)*ss(35.f,-31.f,az);
        color-=pitside*.008f*ss(73.f,23.f,abs(az))*ss(207.f,791.f,depth);
        color+=float3(.004,.011,.018)*ss(25.1f,27.37f,t)*ss(31.53f,29.57f,t)*ss(693.f,419.f,depth)*ss(132.f,52.f,az);
        color-=wall*ss(354.f,791.f,depth)*.063f*ss(56.f,13.f,az);
        float plunge=ss(29.21f,31.62f,t)*ss(36.8f,34.1f,t);
        float level=ss(261.f,796.f,depth)*ss(2021.f,1374.f,depth);
        float reveal=ss(73.f,36.f,abs(az));
        float fill=.007f+.026f*level+.011f*reveal*level+.023f*lane;
        fill+=.031f*g((az-74.f)/19.61f)*level;
        color+=plunge*float3(.92f,.984f,1.061f)*fill*ss(110.f,411.f,hit);
        color=mix(color,float3(.155,.198,.222),plunge*.097f*ss(411.f,981.f,depth)*ss(89.f,28.f,abs(az)));
    }
    color+=float3(.008,.009,.011)*g((t-27.03f)/.641f)*ss(-1409.f,-1491.f,mile.y);
    color-=.014f*ss(27.67f,28.31f,t)*ss(30.06f,29.61f,t)*ss(473.f,841.f,hit);
    float earth=ss(-1392.f,-1283.f,mile.y)*ss(-1197.f,-1242.f,mile.y);
    float banks=ss(27.33f,28.23f,t)*ss(30.16f,29.74f,t)*ss(127.f,179.f,mile.x);
    color+=earth*banks*ss(98.f,108.f,mile.z)*float3(.034f,.029f,.018f);
    float edge=ss(-1158.f,-1004.f,mile.y)*ss(-649.f,-823.f,mile.y)*ss(222.f,377.f,mile.x);
    color+=edge*banks*float3(.034f,.03f,.023f);
    float nearby=ss(3.f,56.f,mile.z)*ss(201.f,171.f,mile.z);
    float earthTime=ss(29.37f,30.26f,t)*ss(32.26f,31.5f,t);
    color+=nearby*earthTime*(.006f+.019f*ss(109.f,41.f,mile.x))*ss(-1443.f,-1277.f,mile.y);
    float windSide=ss(-1097.f,-1213.f,mile.y)*ss(-1323.f,-1303.f,mile.y);
    color+=nearby*windSide*earthTime*(.019f+.016f*ss(31.f,31.5f,t));
    color+=nearby*g((t-30.31f)/.674f)*ss(-1293.f,-1341.f,mile.y)*ss(22.f,-69.f,mile.x)*.034f;
    float passage=ss(-1409.f,-1371.f,mile.y)*ss(-1297.f,-1334.f,mile.y);
    color-=.042f*passage*g((t-29.38f)/.381f)*ss(118.f,-13.f,mile.x);
    float bankTop=ss(31.33f,31.91f,t)*ss(33.21f,32.74f,t);
    color+=bankTop*nearby*.009f*ss(-1331.f,-1181.f,mile.y);
    dst.write(float4(color,min(hit,62000.f)),id);
}
