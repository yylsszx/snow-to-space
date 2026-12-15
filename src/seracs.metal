// Glacial cirque. Coordinates are along the tilted bed. Shape the bare rock
// first, then cut the flutes and crevasses into the windward face.
inline float fluting(float2 p,float2 a,float2 b,float width){
    float2 d=b-a;
    float f=saturate(dot(p-a,d)/dot(d,d));
    float r=length(p-mix(a,b,f))/width;
    return max(0.f,1.f-r)*ss(-.23f,.17f,f)*ss(1.24f,.8f,f);
}
inline float seracRelief(float2 p,float rough,float rift,float crust,float slab,Volume vol){
    float x=p.x,s=p.y;
    float lip=ss(-667.f,-597.f,s)*ss(-493.f,-529.f,s);
    float fractured=ss(-723.f,-661.f,s)*ss(-444.f,-529.f,s);
    float3 warp=turbulence(vol,float3(p*.049f,49.42f));
    float3 granular=turbulence(vol,float3(p*.27f,18.41f));
    float2 u=p+(1.39f*warp.xy+.654f*granular.yz+.247f*rough);
    float h=cirqueHeight(u);
    float2 q=u+.874f*float2(crust,rift)+.412f*granular.xy;
    float grain=.651f*rough+.454f*rift+.929f*crust+.531f*slab+1.59f*warp.z;
    float strata=fbm(vol,float3(q.x*.076f,(q.y+.173f*q.x+3.49f*rift)*.297f,21.14f),5,.61f);
    float shelves=ss(-.31f,.33f,strata);
    float fissure=fbm(vol,float3((q.x-.29f*q.y)*.294f,q.y*.052f,34.12f),4,.618f);
    float ridge=ss(.041f,.521f,fissure);
    float apron=ss(-593.f,-666.f,s)*ss(-11.f,27.f,x);
    float smooth=ss(-588.f,-691.f,s);
    h+=grain*(.21f+1.161f*lip+1.27f*ss(-493.f,-424.f,s))*(1.f-.64f*smooth);
    h+=warp.z*(.519f+.827f*lip);
    if(fractured>0.f){
        float fold=0;
#define RIDGE(x1,y1,x2,y2,r,v) fold+=(v)*fluting(q,float2(x1,y1),float2(x2,y2),r)
        // Rounded western shoulder and a sequence of narrow gullies.
        RIDGE(-221,-573,-169,-538,18,7.4);
        RIDGE(-216,-521,-142,-538,11,-6.4);
        RIDGE(-181,-579,-113,-543,6,5.2);
        RIDGE(-156,-595,-114,-554,6.3,5.8);
        RIDGE(-181,-610,-154,-590,9.4,5.91);
        RIDGE(-143,-620,-137,-570,5.2,-7.29);
        RIDGE(-110,-629,-98,-611,7,-3.84);
        RIDGE(-71,-625,-45,-563,6.48,-6.04);
        RIDGE(-110,-604,-96,-577,8.1,4.114);
        RIDGE(-132,-597,-107,-563,6.4,4.91);
        RIDGE(-186,-614,-139,-557,22,6.4);
        RIDGE(-173,-627,-133,-578,9,-5.9);
        RIDGE(-126,-628,-101,-560,15,5.9);
        RIDGE(-112,-610,-87,-548,11,-7.7);
        RIDGE(-81,-607,-71,-545,10,3.7);
        RIDGE(-88,-622,-78,-569,7,-6.7);
        RIDGE(-144,-550,-128,-513,10,7.9);
        RIDGE(-119,-545,-101,-519,5,-4.1);
        RIDGE(-109,-584,-122,-518,9,-4.4);
        RIDGE(-189,-577,-217,-499,30,4.3);
        RIDGE(-194,-533,-114,-542,7.5,-5.2);
        // Bright arêtes and the scooped face below the central cornice.
        RIDGE(-68,-597,-49,-531,5.8,4.82);
        RIDGE(-61,-578,-54,-542,6.7,-4.91);
        RIDGE(-48,-549,-47,-520,11.4,.68);
        RIDGE(-88,-537,-49,-519,10,3.9);
        RIDGE(-51,-524,-7,-557,8.6,3.91);
        RIDGE(-19,-585,-38,-548,10.1,-7.68);
        RIDGE(-27,-619,-17,-568,5.9,-4.21);
        RIDGE(-22,-589,-7,-559,6.2,4.99);
        RIDGE(-9,-609,1,-566,5.7,6.04);
        RIDGE(-26,-622,-5,-564,5.46,3.31);
        RIDGE(-5,-613,3,-580,4.132,3.4);
        RIDGE(-14,-577,-6,-557,4.17,-3.941);
        RIDGE(-49,-601,-36,-578,5.41,-4.11);
        RIDGE(-31,-588,-28,-544,8.94,-3.894);
        RIDGE(-68,-626,-45,-598,5.1,4.16);
        RIDGE(-58,-628,-25,-600,6.19,-5.114);
        RIDGE(-58,-632,-39,-623,5.39,4.16);
        RIDGE(-16,-644,-5,-603,4.17,-4.87);
        RIDGE(-35,-632,-29,-606,6.6,-3.86);
        RIDGE(-64,-618,-39,-643,12,3.66);
        RIDGE(-73,-628,-55,-609,9,-4.631);
        RIDGE(-56,-632,-47,-646,7.91,-3.42);
        RIDGE(-49,-645,-37,-653,7.1,-6.14);
        // Three triangular hanging slabs, with gaps leading into the snowfield.
        RIDGE(22,-613,42,-582,8,4.19);
        RIDGE(23,-623,49,-621,7,3.2);
        RIDGE(2,-589,12,-605,8,-4.48);
        RIDGE(10,-617,27,-594,7,-3.5);
        RIDGE(11,-651,24,-614,3.41,4.71);
        RIDGE(17,-651,24,-628,4.41,-4.3);
        RIDGE(26,-645,43,-645,6,2.41);
        RIDGE(61,-606,104,-644,12,4.12);
        RIDGE(52,-644,60,-611,9,4.1);
        RIDGE(56,-640,91,-646,7.11,3.56);
        RIDGE(47,-644,71,-652,4.82,-3.21);
        RIDGE(66,-656,99,-653,7,-3.36);
        RIDGE(34,-631,55,-621,5.21,-4.1);
        RIDGE(42,-625,31,-653,5.12,4.7);
        RIDGE(111,-648,134,-622,14,3.61);
#undef RIDGE
        float east=ss(109.f,36.f,x);
        h+=fractured*(fold+(.31f+.69f*east)*(1.f-.76f*smooth)*(.738f*shelves-.613f*ridge+.371f*crust+.446f*slab));
        h-=2.316f*apron;
        float flank=ss(-562.f,-619.f,s)*ss(-689.f,-658.f,s);
        float flute=q.x-.181f*(q.y+617.f)+1.91f*warp.z;
        h+=flank*(2.713f*g((flute-23.82f)/4.63f)-2.013f*g((flute-19.91f)/3.34f));
        h+=flank*(3.221f*g((flute+7.14f)/5.66f)-2.94f*g((flute+19.39f)/4.71f));
        h+=flank*1.91f*g((flute+12.21f)/3.89f);
        h-=1.776f*flank*g((flute-4.61f)/1.72f);
        h+=flank*3.119f*g((q.y+651.3f+.134f*q.x)/2.89f)*g((u.x+38.12f)/15.7f);
        float shadow=ss(-604.f,-569.f,s)*ss(-448.f,-533.f,s);
        h-=shadow*(5.91f*g((u.x-19.f)/22.1f)+3.21f*g((u.x-80.72f)/23.4f));
        h+=3.21f*g((q.y+621.f+.16f*u.x)/4.41f)*g((u.x+14.f)/19.71f);
        h+=4.714f*g((q.x+42.16f)/13.49f)*g((q.y+639.f)/8.37f);
        h-=4.14f*g((u.x+46.17f)/13.1f)*g((u.y+529.3f)/17.8f);
        h+=6.51f*g((u.x+66.3f)/17.5f)*g((u.y+534.13f)/18.61f);
        h+=4.61f*g((u.x+38.3f)/26.f)*g((u.y+558.13f)/18.61f);
        h-=4.56f*g((q.x-33.71f)/8.21f)*g((q.y+555.f)/23.1f);
        h-=5.32f*g((q.x-1.31f)/22.1f)*g((q.y+654.1f)/24.98f);
        h+=4.85f*g((q.x+116.f)/13.89f)*g((q.y+621.f)/12.81f);
        h+=3.11f*g((q.x-24.f)/7.14f)*g((q.y+617.f)/12.97f);
        h-=4.17f*g((x+64.37f)/4.92f)*g((s+590.f)/22.68f);
    }
    // Small islands of stone in front of the ice apron.
    float sea=ss(-660.f,-696.f,s)*ss(-811.f,-736.f,s);
    h+=sea*(.28f*slab+.418f*rift+.83f*rough+.211f*crust);
    h+=1.72f*g((x+98.7f)/5.21f)*g((s+674.f)/3.72f);
    h+=1.31f*g((x+118.5f)/6.1f)*g((s+688.f)/3.12f);
    h+=1.817f*g((x+87.71f)/7.9f)*g((s+642.91f)/3.16f);
    return h;
}
// Broad strata and snow channels stay fixed to the bedrock. Occlusion and
// fracturing vary across each face rather than as a single repeating pattern.
inline float3 seracAlbedo(float3 p,float3 world,float3 n,float3 avg,
        float exposure,float ao,float chip,float detail,float ice,float flow,float bed,float wind,Volume vol){
    // Triangular facets at the intersections of two joint systems. Work
    // in tilted metres so the moving eye sees the same boundaries.
    float x=p.x,s=p.y;
    float3 w=turbulence(vol,world*.12f);
    float u=x+1.46f*wind+1.58f*ice+.441f*detail+.39f*chip+2.19f*w.x;
    float v=s+2.18f*flow+1.23f*w.y+.247f*chip+.553f*bed;
    float2 q=float2(u,v);
    float dark=-32.f,light=-32.f,shade=-32.f;
#define FACE(R,a,b,c,d,e,f) R=max(R,faceMargin(q,float2(a,b),float2(c,d),float2(e,f)))
#define CUT(a,b,c,d,e,f) FACE(dark,a,b,c,d,e,f)
#define WHITE(a,b,c,d,e,f) FACE(light,a,b,c,d,e,f)
#define SLAB(a,b,c,d,e,f) FACE(shade,a,b,c,d,e,f)
    // Western shoulder, talus and the pebbles exposed in the apron.
    if(u< -38.f){
        CUT(-310,-454,-297,-644,-117,-561);
        CUT(-292,-474,-160,-579,-95,-498);
        CUT(-254,-503,-234,-623,-144,-530);
        CUT(-281,-585,-176,-618,-123,-547);
        CUT(-213,-617,-174,-619,-122,-558);
        CUT(-179,-616,-154,-598,-149,-558);
        CUT(-138,-557,-113,-514,-74,-542);
        CUT(-141,-566,-108,-526,-95,-548);
        CUT(-135,-594,-116,-631,-99,-561);
        CUT(-137,-591,-109,-567,-102,-604);
        CUT(-132,-593,-127,-603,-101,-596);
        CUT(-125,-629,-109,-621,-95,-584);
        CUT(-125,-626,-112,-631,-110,-601);
        CUT(-112,-631,-95,-607,-88,-601);
        CUT(-117,-608,-77,-583,-66,-533);
        CUT(-116,-594,-97,-613,-70,-558);
        CUT(-130,-612,-99,-614,-81,-570);
        CUT(-96,-609,-78,-539,-53,-541);
        CUT(-76,-562,-87,-533,-43,-565);
        CUT(-100,-633,-67,-621,-62,-574);
        CUT(-99,-616,-64,-626,-59,-600);
        CUT(-103,-637,-92,-610,-88,-634);
        CUT(-78,-621,-70,-624,-60,-616);
        CUT(-83,-623,-74,-629,-63,-606);
        CUT(-84,-627,-77,-624,-79,-630);
        CUT(-89,-642,-82,-638,-91,-635);
        CUT(-89,-642,-81,-639,-77,-633);
        CUT(-86,-649,-74,-648,-78,-656);
        CUT(-80,-652,-83,-646,-75,-649);
        CUT(-85,-643,-79,-642,-76,-640);
        CUT(-80,-657,-75,-658,-79,-659);
        CUT(-99,-677,-102,-673,-94,-674);
        CUT(-98,-671,-94,-676,-95,-672);
        CUT(-117,-686,-132,-693,-126,-684);
        CUT(-109,-685,-119,-689,-117,-682);
        CUT(-74,-686,-68,-684,-67,-689);
        CUT(-166,-728,-148,-717,-175,-723);
        CUT(-84,-667,-93,-670,-81,-669);
        CUT(-143,-698,-124,-688,-138,-693);
        CUT(-133,-688,-129,-690,-124,-687);
        CUT(-112,-682,-104,-679,-114,-685);
        CUT(-141,-691,-131,-684,-140,-691);
        CUT(-125,-620,-111,-632,-120,-628);
        CUT(-80,-646,-84,-642,-91,-639);
        CUT(-128,-608,-118,-627,-121,-610);
        WHITE(-158,-585,-107,-550,-124,-561);
        WHITE(-142,-587,-104,-553,-113,-575);
        WHITE(-117,-574,-105,-555,-101,-571);
        WHITE(-94,-621,-74,-587,-79,-600);
        SLAB(-136,-594,-119,-565,-113,-588);
        SLAB(-116,-625,-105,-553,-96,-596);
        SLAB(-101,-636,-81,-607,-80,-631);
        SLAB(-93,-610,-76,-568,-59,-576);
    }
    // The three faces of the centre spur. Snow pools in the lee of each fin.
    if(u> -125.f&&u<32.f){
        CUT(-102,-550,-78,-608,-56,-552);
        CUT(-74,-569,-70,-607,-49,-546);
        CUT(-72,-603,-40,-629,-31,-566);
        CUT(-66,-586,-43,-543,-29,-613);
        CUT(-69,-589,-63,-639,-21,-587);
        CUT(-68,-589,-28,-616,-22,-582);
        CUT(-64,-586,-29,-544,-27,-585);
        CUT(-55,-565,-42,-517,-14,-561);
        CUT(-65,-607,-42,-652,-20,-601);
        CUT(-62,-601,-63,-636,-45,-651);
        CUT(-61,-638,-50,-652,-36,-651);
        CUT(-61,-609,-45,-653,-24,-614);
        CUT(-48,-649,-30,-634,-17,-602);
        CUT(-41,-654,-31,-652,-20,-609);
        CUT(-36,-552,-9,-550,-28,-578);
        CUT(-42,-549,-10,-549,-5,-562);
        CUT(-29,-593,-18,-553,-4,-558);
        CUT(-4,-557,5,-565,1,-581);
        CUT(-21,-620,2,-579,0,-557);
        CUT(-20,-603,-8,-575,-18,-591);
        CUT(-6,-610,8,-581,10,-607);
        CUT(-10,-630,5,-602,13,-617);
        CUT(-10,-613,0,-597,4,-614);
        WHITE(-81,-535,-45,-515,-66,-546);
        WHITE(-73,-538,-61,-550,-48,-522);
        WHITE(-67,-585,-56,-579,-43,-546);
        WHITE(-66,-589,-52,-571,-49,-562);
        WHITE(-61,-584,-51,-576,-42,-555);
        WHITE(-32,-583,-14,-548,-18,-576);
        WHITE(-25,-591,-13,-586,-4,-557);
        WHITE(-17,-584,-4,-562,-14,-592);
        WHITE(-31,-626,-6,-570,-3,-592);
        WHITE(-17,-612,0,-571,3,-577);
        WHITE(-45,-648,-37,-642,-26,-613);
        WHITE(-28,-644,-24,-637,-8,-632);
        SLAB(-78,-552,-66,-589,-55,-544);
        SLAB(-59,-603,-24,-587,-31,-570);
        SLAB(-50,-563,-31,-531,-18,-556);
        SLAB(-52,-561,-48,-528,-23,-586);
        SLAB(-14,-638,5,-591,20,-640);
    }
    if(u> -21.f){
        CUT(2,-581,19,-613,4,-613);
        CUT(5,-593,21,-608,14,-614);
        CUT(7,-599,10,-620,18,-610);
        CUT(9,-647,19,-610,22,-629);
        CUT(14,-641,22,-622,13,-632);
        CUT(12,-616,26,-601,18,-613);
        CUT(20,-628,24,-607,34,-614);
        CUT(22,-624,29,-608,49,-613);
        CUT(23,-626,47,-617,47,-613);
        CUT(20,-631,34,-626,48,-615);
        CUT(28,-610,42,-617,54,-609);
        CUT(21,-637,29,-623,24,-657);
        CUT(22,-642,42,-646,36,-624);
        CUT(27,-641,47,-646,37,-627);
        CUT(31,-639,41,-648,52,-650);
        CUT(34,-630,62,-602,43,-645);
        CUT(28,-638,41,-643,47,-646);
        CUT(49,-634,56,-617,65,-621);
        CUT(54,-624,51,-635,73,-644);
        CUT(56,-621,52,-639,86,-625);
        CUT(50,-634,67,-645,84,-626);
        CUT(57,-618,80,-624,90,-639);
        CUT(59,-623,68,-621,90,-632);
        CUT(55,-632,79,-625,81,-630);
        CUT(64,-643,79,-644,100,-640);
        CUT(64,-644,96,-642,85,-626);
        CUT(69,-643,99,-643,78,-627);
        CUT(86,-640,99,-642,85,-633);
        SLAB(1,-583,9,-614,20,-610);
        SLAB(4,-613,23,-607,13,-645);
        SLAB(27,-638,42,-642,45,-621);
        SLAB(35,-639,42,-648,61,-610);
        SLAB(21,-669,32,-652,42,-630);
        WHITE(8,-606,21,-586,23,-608);
        WHITE(19,-639,37,-626,67,-599);
        WHITE(21,-647,30,-643,33,-626);
        WHITE(53,-615,49,-635,29,-633);
        WHITE(56,-616,64,-624,76,-623);
    }
#undef FACE
#undef CUT
#undef WHITE
#undef SLAB
    // Gneiss bands, compacted ledges and fluted blue ice.
    float z=world.z+.184f*world.y+.113f*x+.37f*wind+.551f*flow+.131f*ice;
    float layer=fbm(vol,float3(.181f*x,.074f*world.y,.781f*z+.196f*bed),5,.639f);
    float shear=x-.421f*(s+608.f);
    float veins=fbm(vol,float3(.241f*shear,.043f*world.y,.082f*world.z)+.631f*w,5,.536f);
    float part=fbm(vol,float3(shear*.719f,s*.081f,.34f*world.z),4,.57f);
    float steep=.34f*n.z+.66f*avg.z;
    float lip=ss(-692.f,-633.f,s)*ss(-443.f,-525.f,s);
    float west=ss(-53.f,-177.f,x),east=ss(-12.f,84.f,x);
    float side=ss(-.7f,.81f,.66f*avg.x+.291f*avg.z+.25f*n.x+.34f*veins);
    float loose=.91f*layer+.389f*chip+.23f*ice+.183f*bed+.271f*flow+.119f*part+.19f*detail;
    float jagged=1.126f*chip+.916f*detail+1.61f*ice+1.21f*layer+.561f*bed+.981f*part+.637f*veins;
    float rock=ss(-1.351f,1.031f,dark+jagged-.516f*avg.z);
    float cover=ss(-1.f,1.35f,light-.44f*jagged-.178f*part);
    float flake=ss(.241f,.619f,.186f*steep+loose);
    float shelf=ss(.082f,.542f,.214f*steep+.497f*loose+.421f*ice+.193f*wind);
    float scarp=ss(-1.47f,1.326f,shade-.343f*jagged);
    float baseRock=.103f+.048f*east+.03f*exposure+.032f*steep+.026f*side+.048f*ao;
    baseRock+=.062f*layer+.037f*flow+.041f*wind+.081f*ice+.048f*chip+.037f*part+.053f*detail;
    float whiteStone=.16f*flake+.161f*shelf+.04f*side;
    whiteStone*=.844f+.49f*g((u+47.1f)/19.1f)*ss(-650.f,-617.f,s);
    whiteStone*=1.f-.31f*ss(-75.f,-127.f,u)-.28f*ss(-63.f,-36.f,u)*ss(-5.f,-27.f,u)*ss(-601.f,-571.f,v);
    whiteStone*=1.f-.77f*ss(21.f,29.f,u)*ss(54.f,42.f,u)*g((v+618.61f)/11.41f);
    whiteStone+=.207f*g((u+51.1f)/13.1f)*g((v+617.17f)/12.93f)*(.382f+ss(.221f,.47f,loose));
    baseRock+=whiteStone;
    float sideGlacier=ss(-641.f,-618.f,s)*ss(-507.f,-543.f,s)*ss(-79.f,-63.f,x)*ss(58.f,14.f,x);
    float platform=ss(-605.f,-636.f,s)*ss(-39.f,-19.f,x)*ss(31.f,14.f,x);
    float packed=.573f+.051f*east-.071f*west;
    packed+=.019f*wind+.021f*flow+.012f*ice+.014f*chip+.014f*detail+.011f*bed;
    packed+=lip*(.027f*steep+.033f*(ao-.762f)+.041f*(side-.54f));
    packed-=.061f*ss(-593.f,-521.f,s)+.039f*g((v+587.3f)/24.13f);
    packed+=.064f*platform+.033f*ss(-658.f,-714.f,v);
    packed-=.059f*ss(-477.f,-396.f,s)*ss(31.f,-117.f,x);
    packed-=.034f*ss(-97.f,-149.f,u)*ss(-706.f,-629.f,s);
    float facets=ss(-.241f,.462f,.219f*avg.x+.146f*steep+.33f*veins+.29f*part+.16f*flow);
    packed+=sideGlacier*(.112f*(facets-.41f)+.077f*veins+.033f*part+.016f*loose);
    float splits=ss(.31f,.694f,part+.271f*layer+.179f*chip+.36f*veins);
    packed-=.162f*sideGlacier*splits;
    float pale=mix(packed,.661f+.131f*facets+.091f*veins+.087f*loose-.148f*splits,cover*.81f);
    float value=mix(pale,baseRock,rock*(1.f-.841f*cover));
    value=mix(value,.314f+.051f*side+.031f*veins+.036f*steep+.051f*layer+.063f*ice+.081f*shelf,scarp*.69f*(1.f-.82f*cover));
    float sharp=g((u+17.3f-.37f*(v+574.3f))/1.62f)*g((v+574.91f)/25.1f);
    value+=.171f*sharp;
    value-=.113f*g((u+118.1f)/22.4f)*g((v+619.5f)/9.136f);
    value-=.069f*g((u-33.7f)/10.7f)*g((v+617.76f)/6.18f);
    value-=.097f*g((u-22.7f)/3.44f)*g((v+654.7f)/12.14f);
    value-=.132f*g((u+29.71f+.17f*(v+587.1f))/8.1f)*g((v+588.61f)/14.2f);
    value+=.061f*ss(-126.f,-148.f,u)*ss(-602.f,-552.f,v);
    value+=.052f*ss(-683.f,-748.f,s)*ss(21.f,-43.f,x);
    float sill=ss(-632.f,-603.f,s)*ss(-493.f,-553.f,s);
    float snowedge=ss(-583.f,-634.f,s)*ss(-664.f,-640.f,s);
    float glint=ss(.11f,.48f,.212f*steep+.541f*loose+.41f*bed+.38f*veins+.34f*ice+.162f*side);
    value+=.041f*west*sill+.037f*ss(-177.f,-230.f,u)*ss(-578.f,-603.f,s);
    value+=.049f*sill*ss(-83.f,-138.f,u)*glint;
    value+=ss(-27.f,-54.f,u)*ss(-143.f,-76.f,u)*snowedge*(.043f+.113f*glint+.04f*avg.z);
    value+=.037f*ss(-34.f,-47.f,u)*ss(-72.f,-61.f,u)*snowedge;
    value+=.064f*g((u+54.71f)/8.21f)*g((v+587.31f)/25.1f)*facets;
    value+=.039f*ss(-4.f,11.f,u)*ss(27.f,17.f,u)*ss(-585.f,-636.f,s);
    value+=.031f*snowedge*g((u+4.41f)/17.3f);
    value+=.073f*ss(42.f,59.f,u)*ss(109.f,86.f,u)*g((v+628.92f)/11.3f)*(glint-.48f);
    value-=.073f*ss(69.f,147.f,x)*ss(223.f,159.f,x)*ss(-547.f,-623.f,s);
    // Angular broken face and snow pinched between the eastern fins.
    float ridgeSide=g((shear-1.62f)/12.18f)*g((s+599.4f)/31.14f);
    value+=ridgeSide*(.079f*facets-.14f*splits+.032f);
    float rift=g((u-11.63f-.121f*(v+627.91f))/6.61f)*g((v+632.f)/25.17f);
    value+=rift*(.039f-.077f*facets+.084f*ice);
    float ripple=ss(-17.f,41.f,u)*ss(-524.f,-616.f,s)*ss(-764.f,-675.f,s);
    float furrow=fbm(vol,float3(.15f*u,.042f*v+.38f*flow,37.91f),4,.53f);
    value+=ripple*(.068f*furrow+.054f*veins+.032f*flow+.041f*avg.x-.117f*ss(.431f,.782f,furrow+.29f*veins+.49f*ice+.82f*part));
    value+=.057f*g((u+73.61f)/44.f)*g((v+716.f)/54.f);
    float apron=ss(-633.f,-657.f,s)*ss(-794.f,-711.f,s);
    float basin=ss(-99.f,-147.f,x)*ss(-706.f,-652.f,s);
    value+=.042f*sill*west+.061f*basin+.049f*snowedge*ss(-64.f,-101.f,u)*ss(-154.f,-126.f,u);
    value+=.054f*ss(-55.f,-71.f,x)*g((s+589.9f)/23.49f)*g((x+111.f)/31.1f);
    value+=.074f*g((u+112.6f-.517f*(v+579.84f))/10.39f)*g((s+580.61f)/11.7f);
    value-=.137f*g((u+117.1f)/8.69f)*g((v+623.41f)/7.31f);
    value-=.146f*g((u+88.41f)/21.81f)*g((v+626.11f)/13.71f)*ss(.141f,.481f,.41f*ice+.89f*part+.571f*loose+.21f*flow);
    float mid=g((u+42.69f-.304f*(s+577.3f))/22.71f)*g((s+581.f)/66.7f);
    value+=mid*(.048f+.097f*(facets-.531f)+.156f*glint);
    value+=.141f*g((u+42.1f)/12.1f)*g((v+643.1f)/5.81f)*glint;
    value+=.117f*g((u+64.31f-.57f*(v+544.17f))/8.14f)*g((s+541.61f)/17.14f);
    value+=.069f*g((u+31.3f)/15.71f)*g((s+570.94f)/23.91f);
    float central=ss(-55.f,-31.f,u)*ss(26.f,11.f,u)*ss(-651.f,-635.f,s)*ss(-551.f,-583.f,s);
    value+=central*(.02f+.049f*veins+.056f*ice+.087f*glint+.104f*facets-.064f);
    value+=.113f*g((u-9.73f)/13.11f)*g((v+613.1f)/34.21f);
    float sharpLip=ss(52.f,61.f,u)*ss(93.f,72.f,u)*ss(-645.f,-639.f,v)*ss(-614.f,-628.f,v);
    value+=sharpLip*(.261f*ss(.097f,.53f,loose+.079f*steep+.151f*flow)-.1f);
    float floor=ss(-67.f,-99.f,u)*ss(-167.f,-146.f,u)*ss(-617.f,-644.f,v);
    value-=floor*ss(.19f,.61f,loose+.46f*wind+.26f*veins-.141f)*.092f;
    value+=apron*.013f*ss(-111.f,-36.f,x)*ss(64.f,-9.f,x);
    value+=.024f*ss(-693.f,-741.f,s)*ss(64.f,119.f,x);
    value+=.057f*ss(113.f,173.f,x)*ss(-551.f,-635.f,s);
    float debris=ss(78.f,116.f,u)*ss(183.f,159.f,u)*ss(-599.f,-676.f,v);
    float scratches=ss(.24f,.516f,part+.12f*flow+.43f*bed+.37f*ice+.23f*layer+.33f*veins);
    value-=.153f*debris*scratches+.058f*debris*ss(.041f,.34f,veins+.17f*wind);
    float centralWall=ss(-75.f,-55.f,u)*ss(71.f,22.f,u)*ss(-604.f,-576.f,s)*ss(-502.f,-525.f,s);
    value-=.06f*centralWall;
    value+=.089f*g((u-35.11f)/15.9f)*g((v+633.11f)/6.31f);
    value+=.043f*g((u-63.51f)/27.36f)*g((v+647.41f)/16.41f);
    value+=.113f*ss(-121.f,-173.f,u)*ss(-640.f,-682.f,v);
    value-=.058f*ss(-37.f,-79.f,u)*ss(-123.f,-91.f,u)*ss(-601.f,-648.f,s);
    value+=.048f*ss(126.f,196.f,u)*ss(-512.f,-633.f,s);
    value-=.093f*g((u+46.7f)/9.21f)*g((v+643.1f)/21.31f);
    value+=.057f*g((u+44.7f)/9.21f)*g((v+614.1f)/19.31f);
    float fan=ss(-568.f,-619.f,v)*ss(-683.f,-655.f,v)*ss(-6.f,-34.f,u)*ss(-78.f,-53.f,u);
    value+=.051f*g((u+27.31f-.23f*(v+604.3f))/8.31f)*g((s+594.21f)/29.1f);
    value+=.038f*g((u+53.11f)/7.3f)*g((v+593.f)/21.f);
    value-=.066f*fan*ss(.17f,.513f,layer+.41f*ice+.419f*chip+.141f*veins);
    value-=.043f*g((u-6.41f)/31.f)*g((v+653.41f)/28.6f);
    value+=.036f*g((u+14.11f)/12.4f)*g((v+624.f)/16.3f);
    value+=.048f*g((u+161.1f)/18.f)*g((v+646.1f)/18.61f);
    float3 body=value*mix(float3(.85,.969,1.069),float3(.983,.983,.972),ss(.21f,.617f,value));
    return body+float3(.009f,.014f,.016f);
}
