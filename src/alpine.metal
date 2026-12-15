// A tilted height field follows the full profile from the truck park to
// the polar station. Tilted axes retain vertical and overhanging rock faces.
constant float ca=.83205029434f, sa=.55470019623f;
inline float3 slopeSpace(float3 d){
    return float3(d.x,d.y*ca+d.z*sa,d.z*ca-d.y*sa);
}
inline float3 slopeToWorld(float3 d){
    return float3(d.x,d.y*ca-d.z*sa,d.z*ca+d.y*sa);
}
constant float3 crestOrigin=float3(0,-1772,72);
inline float stripWidth(float y){
    return 271.f+868.f*ss(-1121.f,-852.f,y)-576.f*ss(-260.f,-19.f,y);
}
inline float2 stripUV(float2 p){
    float s=p.y;
    float v=s< -1040.f?(s+1210.f)/850.f:s< -191.f?.2f+(s+1040.f)/1698.f:.7f+(s+191.f)/850.f;
    return float2(.5f+p.x/stripWidth(s),v);
}
inline float2 stripXY(float2 uv){
    float s=uv.y<.2f?-1210.f+uv.y*850.f:uv.y<.7f?-1040.f+(uv.y-.2f)*1698.f:-191.f+(uv.y-.7f)*850.f;
    return float2((uv.x-.5f)*stripWidth(s),s);
}
inline float profile(float s){
    // High passes, intermediate saddle, glacier and the summit edge.
    constexpr float2 points[]={
        {-1140,-20},{-1135,-23.306f},{-1118,-30},{-1103,-41},{-1090,-36},
        {-1078,-34},{-1065,-43},{-1042,-66},{-1009,-69},{-976,-91},
        {-937,-105},{-882,-125},{-845,-140},{-783,-145},{-716,-158},
        {-682,-172},{-645,-166},{-580,-155},{-536,-151},{-496,-190},
        {-423,-201},{-382,-192},{-321,-179},{-277,-165},{-243,-144},
        {-190,-115},{-119,-62},{-86,-46},{-64,-19},{-51,-5},{-33,3.9},
        {-19,5.55},{-8,4.93},{0,-.45},{10,-8},{23,-42},{65,-174}};
    if(s< -1135.f)return (-649.f-sa*s)/ca;
    for(int k=1;k<int(sizeof(points)/sizeof(points[0]));k++){
        float2 a=points[k-1],b=points[k];
        if(s<=b.x)return mix(a.y,b.y,(s-a.x)/(b.x-a.x));
    }
    return -200.f;
}
inline float strata(float2 p,float scale,Volume vol){
    float2 v=p/scale;
    float3 bend=turbulence(vol,float3(v*.84f,18.43f));
    v+=.43f*bend.xy;
    float amount=0,amp=.652f,gain=1.f;
    for(int i=0;i<8;i++){
        float4 a=random4(vol,float3(v,15.2f+i*5.64f));
        float ridge=1.f-abs(1.35f*(a.r-.5f)+.76f*(a.b-.5f));
        float sharp=2.f*ss(.174f,.98f,ridge)-1.f;
        amount+=amp*gain*(.67f*sharp+.77f*(a.g-.5f)-.21f);
        gain=.42f+.58f*ss(-.59f,.68f,sharp);
        v+=.174f*(a.rb-.5f);
        v=rot(v,1.277f)*2.103f+3.1f;
        amp*=.533f;
    }
    return amount;
}
inline float ridgeShape(float x,float s,float3 warp){
    float flank=ss(-1135.f,-1098.f,s)*ss(-1055.f,-1092.f,s);
    float base=ss(-1142.f,-1117.f,s)*ss(-1094.f,-1116.f,s);
    float fin=ss(-1090.f,-1076.f,s)*ss(-1011.f,-1056.f,s);
    float val=0;
    val+=base*(4.4f*g((x-31.f)/22.f)+2.4f*g((x-62.f)/8.f)-4.1f*ss(6.f,-14.f,x));
    val+=flank*(4.85f*g((x-41.f)/27.f)-4.6f*g((x+17.f)/21.f));
    val+=fin*(3.4f*g((x-39.f)/19.f)-13.86f*g((x+17.f)/18.f));
    val+=g((s+1011.f)/22.f)*(8.7f*g((x-49.f)/32.f)+4.8f*g((x+52.f)/23.f));
    val+=g((s+964.f)/55.f)*(12.f*g((x-103.f)/39.f)-6.7f*g((x+12.f)/32.f));
    val+=g((s+825.f)/73.f)*(15.f*g((x+155.f)/78.f)+21.f*g((x-144.f)/93.f));
    val+=g((s+753.f-.09f*x)/32.f)*16.f*g((x-29.f)/29.f);
    float jag=x+.33f*(s+550.f)+19.f*warp.x;
    float glacier=g((s+581.f+.23f*x)/99.f);
    val+=glacier*(15.2f*g((jag+31.f)/29.f)+13.8f*g((jag+84.f)/21.f)
         +16.5f*g((jag+147.f)/48.f)+10.f*g((jag-59.f)/39.f)-8.4f*g((jag+8.f)/11.f));
    float crag=ss(-416.f,-277.f,s)*ss(-49.f,-184.f,s);
    float lip=x-.27f*(s+164.f)+13.f*warp.y;
    val+=crag*(28.f*g((lip+88.f)/52.f)-21.f*g((lip+36.f)/46.f)+11.f*g((lip-15.f)/18.f)
         -15.f*g((lip-108.f)/18.f)+27.f*g((lip-169.f)/38.f));
    float up=ss(-195.f,-107.f,s)*ss(-4.f,-61.f,s);
    float slit=22.f+.11f*(s+46.f)+4.f*warp.x;
    val+=up*(8.3f*g((x+22.f-.15f*(s+32.f))/29.f)-14.1f*g((x-slit)/9.f)
         -18.f*g((x-53.f)/28.f)-9.f*g((x-103.f)/37.f));
    val-=6.8f*g((x-31.f)/8.12f)*g((s+17.f)/26.f);
    val+=ss(-74.f,-28.f,s)*ss(3.f,-21.f,s)*(4.2f*g((x-86.f)/18.f)-4.2f*g((x+59.f)/33.f));
    val-=.136f*max(0.f,abs(x)-126.f)*ss(-123.f,-41.f,s);
    val-=ss(-295.f,-94.f,s)*ss(-77.f,-145.f,x)*55.f;
    float out=ss(-800.f,-651.f,s)*ss(-406.f,-507.f,s);
    float shelf=x-.25f*(s+532.f)+7.39f*warp.x;
    val+=out*(-.224f*clamp(x+45.f,-97.f,230.f)
        +12.f*g((shelf+38.f)/13.f)+13.f*g((shelf+104.f)/19.f)
        +12.f*g((shelf-24.f)/19.f)-7.f*g((shelf-73.f)/18.f));
    float spire=ss(-399.f,-250.f,s)*ss(-89.f,-151.f,s);
    float ledge=x-.26f*(s+239.f)+18.f*warp.x;
    val+=spire*(32.4f*exp(-abs(ledge+49.f)/31.f)+19.f*exp(-abs(ledge-46.f)/28.f)
       -28.6f*g((ledge-10.f)/33.f)+32.f*exp(-abs(ledge-145.f)/30.f)
       -16.f*g((ledge+136.f)/41.f));
    float tower=ss(-277.f,-156.f,s)*ss(-28.1f,-78.f,s);
    float shoulder=x-.183f*(s+64.f)+12.4f*warp.x+3.1f*warp.y;
    val+=tower*(9.5f*g((shoulder+12.f)/16.f)+8.66f*g((shoulder-21.f)/11.6f)
        +9.2f*g((shoulder-72.f)/17.f)-14.5f*g((shoulder-41.f)/7.3f)
        +18.f*g((shoulder+111.f)/45.f));
    val-=ss(-19.f,-68.f,x)*ss(-197.f,-79.f,s)*27.f;
    val+=7.1f*g((x+79.f)/18.f)*g((s+68.f)/38.f);
    return val;
}
// Intersected faces of fractured rock. A feature's nearest joint sets its
// bevel, the two cell coordinates define the local angle of the exposed slab.
inline float talus(float2 p,Volume vol){
    float2 cell=floor(p),rel=fract(p);
    float nearest=8.f,next=10.f,plane=0;
    for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){
        float2 tile=float2(x,y);
        float4 rnd=random4(vol,float3(cell+tile,8.0));
        float2 delta=rel-tile-(.067f+.866f*rnd.xy);
        float d=dot(delta,delta);
        if(d<nearest){
            next=nearest;
            nearest=d;
            plane=(rnd.w-.50f)*.61f+dot(rnd.zw-.5f,delta)*.58f;
        }else next=min(next,d);
    }
    float bevel=min(.31f,(next-nearest)*1.26f)-.21f;
    return plane+bevel;
}
// Shape of a broken, sloping outcrop. Its outer edge is a series of
// bevelled planes, with a different dip along and across the ridge.
inline float bench(float2 p,float x,float y,float w,float h,float dip=0,float shear=0){
    float2 d=p-float2(x,y);
    float2 a=abs((d-d.yx*float2(dip,shear))/float2(w,h));
    return 1.f-max(max(a.x,a.y),.691f*(a.x+a.y));
}
inline float benchZone(float2 p){
    float x=p.x,s=p.y;
    float zone=ss(-80.f,-61.f,x)*ss(104.f,84.f,x)*ss(-1139.f,-1131.f,s)*ss(-970.39f,-988.6f,s);
    return zone*(1.f-ss(-11.f,-25.f,x)*ss(-1064.f,-1108.f,s));
}
inline float benchShape(float2 p){
    float b=-2.f;
    float x=p.x,s=p.y;
    if(s< -1102.f){
        // Foreground shelf, broken into two blocks by a snow tongue.
        b=max(b,bench(p,22.16,-1120.97,13.6,4.93,.13,.082));
        b=max(b,bench(p,6.99,-1115.17,7.09,2.91,.507,.111));
        b=max(b,bench(p,13.39,-1115.71,6.03,2.91,.24,.26));
        b=max(b,bench(p,20.18,-1115.67,8.34,3.128,.351,-.12));
        b=max(b,bench(p,29.84,-1117.54,6.29,3.97,.29,-.14));
        b=max(b,bench(p,21.56,-1123.08,7.9,3.32,.34,.4));
        b=max(b,bench(p,35.69,-1117.67,2.42,3.25,-.47,.05));
        b=max(b,bench(p,13.41,-1121.21,6.2,4.78,.17,-.061));
        b=max(b,bench(p,6.2,-1119.67,5.44,3.46,-.17,-.279));
        b=max(b,bench(p,-4.65,-1117.46,13.81,1.7,.14,.107));
        b=max(b,bench(p,-9.2,-1114,3.58,1.05,.36,.17));
        b=max(b,bench(p,34.42,-1121.79,3.28,5.86,-.286,-.07));
        b=max(b,bench(p,30.26,-1120.78,5.06,3.84,-.78,-.12));
        b=max(b,bench(p,26.94,-1122.2,2.11,3.31,-.371,.04));
        b=max(b,bench(p,16.83,-1126.24,2.67,1.047,.32,-.21));
        b=max(b,bench(p,31.3,-1127.31,3.83,.612,.46,.13));
        b=max(b,bench(p,10.37,-1131.22,3.16,3.71,.176,.28));
        b=max(b,bench(p,6.78,-1132.1,2.35,1.616,.63,.138));
        b=max(b,bench(p,43.09,-1132.42,3.729,1.12,-.37,-.15));
        b=max(b,bench(p,48.18,-1116.27,1.314,6.45,.415,.1));
        b=max(b,bench(p,55.73,-1117.68,6.71,9.28,.37,.07));
        b=max(b,bench(p,58.42,-1125.63,4.8,4.274,.176,.073));
        b=max(b,bench(p,40.96,-1107.2,2.037,1.57,.619,-.54));
        b=max(b,bench(p,.59,-1120.88,2.023,1.933,-.38,.01));
        b=max(b,bench(p,-2.68,-1117.41,4.819,1.373,.288,.341));
        b=max(b,bench(p,-9.97,-1120.92,6.841,1.161,.914,.168));
        b=max(b,bench(p,-7.9,-1121.2,1.036,1.4,.571,.11));
        b=max(b,bench(p,5.18,-1116.27,2.63,4.176,-.31,.59));
        b=max(b,bench(p,2.17,-1103.62,3.63,1.177,.31,-.04));
        b=max(b,bench(p,12.49,-1108.09,3.65,1.32,.22,-.191));
        b=max(b,bench(p,15.79,-1110.71,3.016,2.79,.18,.11));
        b=max(b,bench(p,19.51,-1109.1,2.97,1.731,.703,.224));
        b=max(b,bench(p,21.52,-1106.31,1.293,2.01,.183,.28));
        b=max(b,bench(p,29.15,-1124.07,1.781,2.441,-.467,.41));
        b=max(b,bench(p,35.92,-1122.91,2.612,3.659,-.281,.211));
        b=max(b,bench(p,36.64,-1117.38,3.016,1.581,-.376,.23));
        b=max(b,bench(p,35.26,-1112.61,1.628,2.361,.31,-.24));
        b=max(b,bench(p,27.71,-1114.66,5.271,1.997,.479,-.261));
        b=max(b,bench(p,38.88,-1106.32,1.316,2.481,-.49,-.11));
        b=max(b,bench(p,37.87,-1104.29,2.23,1.567,-.19,.11));
        b-=.631f*ss(-1119.18f,-1126.28f,s)*g((x-29.03f+.812f*(s+1122.1f))*1.31f);
        b-=.82f*ss(-1119.14f,-1125.61f,s)*g((x-26.21f+.641f*(s+1122.62f))*.64f);
        b-=.43f*g((x-1.839f)*.596f)*g((s+1119.83f)*.392f);
    }
    if(s> -1109.f&&s< -1051.f){
        // The broken central spine and three great vertical buttresses.
        b=max(b,bench(p,9.46,-1084.19,2.71,10.26,.59,.25));
        b=max(b,bench(p,16.04,-1082.75,6.71,11.02,.421,.231));
        b=max(b,bench(p,11.54,-1073.48,2.14,5.1,.38,.12));
        b=max(b,bench(p,18.04,-1073.12,2.38,6.08,.581,.16));
        b=max(b,bench(p,22.27,-1082.44,3.84,9.22,.492,.1));
        b=max(b,bench(p,25.2,-1070.91,2.024,3.94,.579,.248));
        b=max(b,bench(p,27.45,-1084.74,6.71,5.8,.49,.379));
        b=max(b,bench(p,29.87,-1078.31,2.192,6.88,.362,.292));
        b=max(b,bench(p,34.14,-1088.67,2.97,9.43,.085,-.114));
        b=max(b,bench(p,33.24,-1083.67,2.16,5.86,.182,.613));
        b=max(b,bench(p,36.64,-1090.33,1.16,6.01,-.03,.051));
        b=max(b,bench(p,43.17,-1083.95,4.981,7.84,.16,-.41));
        b=max(b,bench(p,46.86,-1085.74,2.67,6.713,-.193,.338));
        b=max(b,bench(p,48.76,-1093.32,2.438,3.27,-.076,.061));
        b=max(b,bench(p,42.33,-1076.1,1.28,4.64,.091,.041));
        b=max(b,bench(p,46.32,-1078.92,6.32,3.83,-.087,-.147));
        b=max(b,bench(p,53.29,-1083.85,4.598,4.42,.19,-.173));
        b=max(b,bench(p,60.57,-1086.12,6.56,3.78,-.327,.12));
        b=max(b,bench(p,53.38,-1094.13,6.84,2.634,-.613,.196));
        b=max(b,bench(p,69.64,-1089.33,5.319,4.012,-.721,-.55));
        b=max(b,bench(p,53.6,-1094.63,4.86,1.94,-.07,.088));
        b=max(b,bench(p,30.13,-1093.21,4.34,2.72,.136,-.19));
        b=max(b,bench(p,33.59,-1095.21,3.88,1.713,.106,.141));
        b=max(b,bench(p,47.39,-1092.28,2.281,3.23,.29,-.116));
        b=max(b,bench(p,33.85,-1080.21,1.8,2.38,.411,.21));
        b=max(b,bench(p,24.18,-1073.44,2.81,2.811,.186,.211));
        b=max(b,bench(p,3.51,-1095.41,2.03,3.63,.55,.2));
        b=max(b,bench(p,66.54,-1076.44,1.2,2.761,-.61,.41));
        b=max(b,bench(p,35.14,-1071.38,.537,4.347,.288,.3));
        b=max(b,bench(p,37.4,-1103.28,2.62,.99,-.588,.32));
        b=max(b,bench(p,39.1,-1106.66,1.513,.681,-.54,-.9));
        b=max(b,bench(p,.13,-1081.54,1.261,1.34,.39,.43));
        b=max(b,bench(p,16.64,-1090.52,3.48,5.251,.52,.23));
        b=max(b,bench(p,11.717,-1095.38,3.12,3.419,.61,.29));
        b=max(b,bench(p,29.77,-1085.21,3.31,6.18,.38,.24));
        b=max(b,bench(p,39.83,-1086.11,3.15,6.191,.17,-.08));
        b=max(b,bench(p,42.17,-1090.11,4.72,3.641,-.011,-.254));
        b=max(b,bench(p,45.93,-1087.07,3.5,5.67,.032,.34));
        b=max(b,bench(p,45.3,-1077.61,7.91,3.78,-.62,-.069));
        b=max(b,bench(p,49.11,-1081.14,6.72,3.211,.671,-.431));
        b=max(b,bench(p,55.16,-1086.41,7.32,4.76,.42,.01));
        b=max(b,bench(p,63.47,-1088.02,10.6,5.124,-.079,-.266));
        b=max(b,bench(p,49.78,-1094.641,4.178,3.061,.711,.028));
        b=max(b,bench(p,46.231,-1092.89,2.189,3.892,.128,-.219));
        b=max(b,bench(p,37.41,-1082.38,1.72,5.614,.05,-.219));
        b=max(b,bench(p,25.31,-1082.31,2.35,5.161,.47,-.1));
        b=max(b,bench(p,7.36,-1074.73,1.41,5.291,.602,.14));
        b=max(b,bench(p,3.42,-1094.14,2.36,1.69,.541,.194));
        b=max(b,bench(p,2.49,-1101.941,4.042,2.29,.375,.148));
        b=max(b,bench(p,-10.217,-1095.61,2.291,1.283,.473,.331));
        b=max(b,bench(p,-16.41,-1098.11,5.722,1.261,.473,.331));
    }
    if(s> -1072.f){
        // Shoulder to the west, then the shelves above the approaching convoy.
        b=max(b,bench(p,-43.11,-1043.27,12.6,6.552,.8,.217));
        b=max(b,bench(p,-32.2,-1042.63,8.4,3.129,.413,.174));
        b=max(b,bench(p,-13.87,-1041.92,9.48,9.66,-.08,.07));
        b=max(b,bench(p,-17.7,-1048.81,3.741,7.1,.44,.073));
        b=max(b,bench(p,-46.27,-1040.93,4.34,9.64,.47,.111));
        b=max(b,bench(p,-25.58,-1041.63,6.87,3.71,.27,.168));
        b=max(b,bench(p,-8.76,-1047.43,6.941,7.89,-.34,.01));
        b=max(b,bench(p,-9.13,-1046.14,6.142,6.047,.121,-.178));
        b=max(b,bench(p,-5.42,-1050.94,7.104,6.111,.371,-.341));
        b=max(b,bench(p,-11.96,-1047.761,5.72,11.559,.219,.171));
        b=max(b,bench(p,-30.41,-1047.361,13.34,5.99,.13,.121));
        b=max(b,bench(p,-46.92,-1048.12,8.49,9.66,.23,.22));
        b=max(b,bench(p,-37.21,-1033.49,9.71,3.681,.615,.299));
        b=max(b,bench(p,-35.41,-1029.161,6.431,2.19,.09,.071));
        b=max(b,bench(p,-30.48,-1027.26,9.781,1.861,.219,.136));
        b-=.789f*g((s+1035.6f-.312f*(x+28.f))*.271f)*g((x+28.f)*.092f);
        b=max(b,bench(p,-26.08,-1013.21,26.7,3.643,.367,.388));
        b=max(b,bench(p,-43.76,-1014.97,6.67,4.116,.294,.381));
        b=max(b,bench(p,-48.431,-1024.92,4.82,9.41,.367,-.026));
        b=max(b,bench(p,28.94,-1034.36,5.04,4.79,.05,-.048));
        b=max(b,bench(p,34.2,-1011.24,15.32,8.1,.886,.161));
        b=max(b,bench(p,17.57,-1007.17,5.61,2.341,.636,.311));
        b=max(b,bench(p,50.2,-1006.6,9.472,5.931,.46,.264));
        b=max(b,bench(p,35.44,-988.73,13.2,5.8,.19,-.041));
        b=max(b,bench(p,19.52,-989.44,4.93,4.086,.517,-.61));
        b=max(b,bench(p,21.13,-993.31,2.14,4.102,.087,.43));
        b=max(b,bench(p,25.64,-991.74,6.62,2.79,.514,.329));
        b=max(b,bench(p,31.5,-989.93,6.17,2.93,.324,.276));
        b=max(b,bench(p,41.77,-989.39,6.6,4.59,-.31,-.234));
        b=max(b,bench(p,45.5,-993.04,3.31,2.09,-.6,-.28));
        b=max(b,bench(p,54.12,-983.21,3.61,3.29,-.18,.97));
        b=max(b,bench(p,60.35,-984.67,5.286,1.52,.44,.07));
        b=max(b,bench(p,71.5,-989.91,9.13,7.92,-.41,.291));
        b=max(b,bench(p,82.31,-986.19,7.934,6.941,.33,.071));
        b=max(b,bench(p,92.19,-996.45,8.161,2.431,.51,-.14));
        b=max(b,bench(p,66.31,-998.51,10.937,3.919,-.048,.317));
        b=max(b,bench(p,55.4,-1009.77,5.427,2.719,.421,.13));
        b=max(b,bench(p,45.44,-1016.44,2.719,5.714,-.216,-.22));
        b=max(b,bench(p,34.77,-1019.48,10.295,5.479,-.36,-.196));
        b=max(b,bench(p,28.31,-1022.99,4.07,4.83,.41,.244));
        b=max(b,bench(p,22.1,-1015.42,6.543,2.2,.35,.191));
        b=max(b,bench(p,24.71,-1010.39,3.993,1.17,.16,.159));
        b=max(b,bench(p,28.481,-1031.622,5.04,2.47,.27,-.3));
        b=max(b,bench(p,27.4,-1034.47,5.952,2.572,-.24,-.13));
        b=max(b,bench(p,-14.311,-1021.927,1.753,1.266,.19,-.181));
        b=max(b,bench(p,-11.63,-1015.326,7.311,1.5,.11,.28));
        b=max(b,bench(p,-29.991,-1014.516,13.12,3.682,.73,.03));
        b=max(b,bench(p,-39.02,-1016.86,6.379,4.99,.57,.219));
        b=max(b,bench(p,-43.339,-1019.47,9.12,5.41,.689,.317));
        b=max(b,bench(p,-50.91,-1021.46,6.51,4.33,.247,.56));
        b=max(b,bench(p,-56.84,-1025.11,3.144,3.27,.598,.11));
        b=max(b,bench(p,-5.2,-996.782,3.138,4.317,.21,.251));
        b=max(b,bench(p,-9.83,-1005.109,4.66,6.269,.71,.32));
        b=max(b,bench(p,-12.04,-1009.8,2.63,3.61,.62,.56));
        b=max(b,bench(p,-61.31,-987.33,5.12,2.617,.46,-.07));
        b=max(b,bench(p,-46.33,-989.61,3.316,.616,.62,-.036));
    }
    if(s> -1105.f&&s< -1062.f) {
        float q=x-.519f*(s+1087.f);
        float scoop=g((s+1076.83f)*.136f);
        b-=scoop*(.82f*g((q-16.4f)*.602f)+.781f*g((q-23.52f)*.39f));
        b-=.43f*g((x-26.17f-.356f*(s+1083.36f))*1.23f)*g((s+1084.6f)*.246f);
    }
    return b;
}
inline float2 carveBench(float2 p,Volume vol){
    float2 q=float2(p.x,p.y+1100.f);
    float back=ss(-12.f,4.f,q.y);
    float left=ss(4.3f,-22.5f,q.x);
    float scale=1.f+back*.417f+left*.615f;
    float3 warp=turbulence(vol,float3(q*.41f,79.3f));
    float3 dust=turbulence(vol,float3(q*1.77f,27.22f));
    float2 d=q+(1.14f*warp.xy+.48f*dust.xy)*scale;
    float3 joints=float3(d.xy,38.14f);
    float fine=fbm(vol,3.1f*joints,4,.597f);
    float broad=fbm(vol,joints*.197f,5,.642f);
    float shear=ss(31.f,34.f,d.x)*ss(40.f,37.f,d.x);
    float bend=.323f-.212f*shear-.794f*ss(17.3f,35.f,d.x)*ss(-9.f,-17.f,q.y);
    float2 u=float2(d.x-bend*q.y,d.y-.276f*q.x);
    float2 axis=float2(q.x-bend*q.y,q.y-.314f*q.x);
    float b=benchShape(p+(1.31f*warp.xy+.429f*dust.zy)*scale);
    b+=.231f*broad+.239f*fine+.1f*warp.z;
    float slates=ss(-.237f,.41f,b);
    float pillar=ss(-4.71f,6.f,q.y)*ss(34.f,23.4f,q.y);
    float ridge=ss(13.f,23.f,q.x)*ss(66.f,53.f,q.x);
    float full=pillar*ridge;
    float speed=axis.y/(.71f+scale*.51f)+.131f*broad+.14f*warp.y+.115f*fine;
    float strata=.73f-1.11f*fract(speed);
    float layer=ss(.21f,.03f,seam(speed));
    float cracks=seam((axis.x+.27f*warp.x+.162f*floor(speed))*1.032f);
    float core=ss(.082f,.28f,cracks);
    float chips=talus(u*float2(.549,.646),vol)+.42f*talus(u*float2(1.27,1.34),vol);
    float pyramid=min(1.f,b)*.235f;
    float displaced=(.187f*strata-.171f*layer-.096f*(1.f-core)+.614f*chips+.192f*fine+.126f*broad)*scale;
    float h=basalHeight(p);
    h+=(.096f+.073f*back)*broad+.041f*warp.x+.034f*dust.x;
    h+=slates*(displaced+.138f+pyramid)*(.76f+.31f*full);
    float vertical=d.x-.089f*(d.y-14.f);
    float scarp=ss(-5.1f,9.f,q.y)*ss(26.8f,18.03f,q.y);
    float verticalFace=1.01f*g((vertical-34.68f)*.461f)-1.04f*g((vertical-38.03f)*1.521f);
    verticalFace+=1.136f*g((vertical-46.8f)*.514f)-1.281f*g((vertical-49.1f)*1.221f);
    verticalFace+=.63f*g((vertical-41.36f)*.473f);
    h+=verticalFace*scarp;
    // Plucked buttresses. The snow on the top edge smooths out the horizontal breaks.
    float2 ledge=q+.637f*warp.xy+.307f*dust.yz;
    float xx=ledge.x,yy=ledge.y;
    float rib=xx-.125f*(yy-13.f)+.37f*warp.z+.39f*fine+.427f*broad;
    float spine=ss(-1.09f,5.1f,yy)*ss(24.43f,20.3f,yy);
    float top=ss(1.17f,7.47f,yy)*ss(27.94f,21.18f,yy);
    float shelf=ss(28.1f,32.f,rib)*ss(40.141f,36.3f,rib);
    float panel=ss(37.09f,40.466f,rib)*ss(50.31f,46.87f,rib);
    float cliff=ss(28.f,36.f,rib)*ss(69.2f,59.1f,rib);
    float ledges=ss(.03f,.51f,seam((yy-.315f*rib+.89f*fine+1.81f*broad)/3.91f));
    float shelfH=-34.42f+.276f*(xx-32.f)+.126f*(yy-6.1f)+.69f*ledges;
    shelfH+=1.764f*ss(32.6f,33.4f,rib)*ss(37.1f,36.3f,rib)-.641f*ss(7.f,2.f,yy);
    float centralH=-31.724f-.561f*(xx-40.33f)+.241f*(yy-9.86f)+1.789f*ledges;
    centralH=max(centralH,-34.08f+.472f*(xx-44.11f)+.191f*(yy-9.f));
    h=mix(h,shelfH+.681f*displaced,shelf*spine*.515f);
    h=mix(h,centralH+.865f*displaced,panel*top*.567f);
    h+=cliff*spine*(-1.416f*g((rib-38.02f)*1.008f)-1.16f*g((rib-48.67f)*1.196f));
    h-=spine*.861f*g((rib-34.7f)*2.75f);
    h+=spine*(1.6f*g((rib-37.25f)*1.51f)-.71f*g((rib-32.4f)*1.63f));
    h+=1.889f*g((xx-34.9f)*.315f)*g((yy-5.12f)*.41f);
    h-=spine*1.365f*g((xx-.59f*(yy-13.f)-43.4f)*.581f);
    h+=1.581f*g((xx-52.17f)*.35f)*g((yy-12.24f)*.33f);
    h-=1.672f*g((xx-58.21f)*.79f)*g((yy-13.41f)*.198f);
    h+=1.41f*g((xx-47.12f)*.242f)*g((yy-6.91f)*.461f);
    float x=q.x;
    float toe=x-.503f*(q.y-16.13f);
    float pillarA=ss(-3.4f,.43f,6.f-abs(toe-18.42f));
    float pillarB=ss(-1.84f,1.041f,3.56f-abs(toe-24.12f));
    h+=g((q.y-15.03f)*.092f)*(1.18f*pillarA-2.1f*g((toe-22.11f)*1.301f)+1.19f*pillarB);
    h+=.819f*ss(13.29f,21.87f,x)*ss(30.28f,27.91f,x)*ss(-.17f,9.67f,q.y)*ss(23.27f,16.81f,q.y);
    h+=1.14f*g((x-10.4f)*.237f)*g((q.y-25.79f)*.173f);
    h+=1.041f*g((x-20.f)*.237f)*g((q.y-10.27f)*.166f);
    h-=1.34f*g((x-28.7f)*.26f)*g((q.y-21.71f)*.298f);
    float rise=ss(-31.f,-19.f,q.y)*ss(-8.f,-14.f,q.y);
    h+=rise*(.227f*ss(6.14f,12.f,x)*ss(29.48f,23.14f,x)+.816f*g((x-37.419f)*.814f));
    float joint=xx+.671f*(yy+22.96f);
    h+=rise*(1.43f*g((joint-34.1f)*.492f)+1.29f*g((joint-28.28f)*.369f));
    h-=rise*(1.71f*g((joint-30.08f)*1.24f)+.912f*g((joint-26.04f)*1.081f));
    float positive=xx-.821f*(yy+21.37f);
    h+=rise*(.84f*g((positive-17.f)*.467f)-1.17f*g((positive-22.6f)*1.3f)+1.19f*g((positive-24.39f)*.961f));
    h+=rise*(.86f*g((xx-1.4f)*.59f)+.81f*g((xx-5.8f)*.57f)+.976f*g((xx-11.3f)*1.06f));
    h+=1.59f*g((xx-16.26f)*.161f)*g((yy+10.41f)*.406f);
    h-=1.131f*g((xx-13.16f)*.716f)*g((yy+13.91f)*.517f);
    float bank=ss(-14.f,-9.67f,yy)*ss(9.7f,3.41f,yy);
    float riblet=xx-.326f*(yy+3.21f)+.22f*fine;
    h+=bank*(.573f*g((riblet-31.46f)*1.09f)-.821f*g((riblet-30.39f)*1.11f));
    h+=bank*(1.f*g((riblet-42.06f)*.451f)-1.02f*g((riblet-39.69f)*.591f)+.671f*g((riblet-13.94f)*.53f));
    h+=.254f*broad*ss(-13.f,1.f,q.y)+.143f*slates*fine;
    float curl=ss(3.f,18.f,yy)*ss(47.f,36.03f,yy)*ss(35.f,23.f,xx);
    float scarpA=xx-.61f*(yy-15.f);
    h-=curl*(.942f*g((scarpA-.216f)*.572f)+1.16f*g((scarpA-16.48f)*1.142f));
    h+=curl*ss(17.f,21.f,yy)*ss(37.f,29.f,yy)*1.41f*slates;
    float vault=xx-.194f*yy;
    h+=ss(34.21f,41.46f,yy)*ss(71.39f,62.31f,yy)*(
          2.08f*g((xx+51.2f)*.183f)+2.25f*g((xx+13.441f)*.133f)-1.17f*g((vault+28.19f)*.517f));
    float ramp=ss(-7.1f,-13.26f,x)*ss(37.8f,42.4f,yy)*ss(81.02f,68.f,yy);
    h+=ramp*.541f*ledges;
    float toeLine=xx-.313f*(yy-54.f);
    h+=ramp*(1.69f*g((xx+12.f)/6.81f)+.71f*g((xx+51.21f)/6.61f)-2.75f*g((xx+22.71f)/3.616f));
    h+=ramp*ss(42.f,48.f,yy)*ss(76.f,60.f,yy)*g((toeLine+8.21f)/6.891f)*1.346f;
    float riseL=ss(-12.f,-4.31f,xx)*ss(13.f,1.87f,xx)*ss(19.f,33.f,yy)*ss(68.f,38.711f,yy);
    float opening=ss(23.f,31.29f,yy)*ss(75.f,54.f,yy);
    h-=riseL*(1.181f*g((toeLine+7.13f)*.489f)+1.363f*g((toeLine+11.2f)*.431f));
    h+=opening*(.741f*broad+1.104f*g((toeLine-16.8f)*.391f)-1.74f*g((toeLine-18.84f)*.838f));
    h+=opening*(1.541f*g((toeLine-34.36f)*.619f)-1.72f*g((toeLine-36.7f)*.58f)+.718f*g((toeLine-47.28f)*.236f));
    h+=.789f*g((d.x-27.11f+.413f*(q.y+23.f))/2.421f)*g((d.y+22.97f)/3.1f);
    h+=.632f*g((d.x-34.81f+.431f*(q.y+22.f))/2.34f)*g((d.y+22.08f)/3.31f);
    h+=1.064f*g((d.x+10.97f)/6.17f)*g((d.y-58.32f)/6.914f);
    h+=2.986f*g((d.x-29.f)/3.74f)*g((d.y-65.71f)/2.41f);
    if(p.y> -1040.f){
        // Wind slab, torn away on the leeward side of the truck road.
        float e=p.y+1000.f+.616f*warp.y+.334f*dust.x;
        float u=p.x+1.04f*warp.x+.576f*dust.z;
        float shelf=ss(1.381f,6.217f,e)*ss(24.5f,11.61f,e);
        float peak=ss(12.21f,21.17f,u)*ss(49.12f,37.81f,u);
        float broken=ss(1.f,9.f,e)*ss(28.f,16.f,e);
        float icePad=ss(28.1f,43.3f,u)*ss(86.7f,57.4f,u);
        float gully=g((u-.418f*e-16.32f)/.98f)+g((u-.481f*e-23.19f)/1.12f);
        float layer=ss(.42f,.119f,seam(.31f*e-.176f*u+.077f*fine));
        h+=shelf*peak*(5.437f-.071f*(u-23.61f)-1.86f*gully+.893f*layer+.712f*fine);
        h+=2.74f*g((e-6.83f)/2.943f)*g((u-22.71f)/3.581f);
        h-=1.872f*g((u-.423f*(e-8.f)-23.6f)/.641f)*g((e-8.3f)/4.41f);
        h-=3.19f*g((u-36.93f)/11.6f)*g((e-1.8f)/5.89f);
        h+=broken*icePad*(3.1f*broad+1.32f*fine+2.68f*g((u-46.67f)/3.271f)-1.79f*g((u-52.71f)/3.14f));
        float west=ss(-4.2f,-15.29f,u)*ss(-65.f,-39.f,u)*ss(-26.f,-16.4f,e)*ss(-5.1f,-9.43f,e);
        h+=west*(2.21f+2.176f*ss(.51f,.03f,seam((u-.74f*e)*.121f+.117f*fine))+.96f*layer);
        h-=g((u+55.281f)/7.16f)*g((e+24.46f)/5.301f)*3.017f;
        float pillar=ss(21.73f,26.f,u)*ss(34.86f,31.43f,u)*g((e+33.03f)/3.174f);
        h+=pillar*(.943f*slates-.637f*layer);
        h+=ss(-36.f,-31.f,e)*ss(-3.f,-9.f,e)*ss(20.f,35.f,u)*ss(58.f,49.f,u)*
            (2.18f*g((e+18.71f)/3.91f)+1.18f*layer+1.32f*broad+1.18f*chips-.671f*g((u-38.f)/1.081f));
    }
    return float2(h,saturate(.512f+.422f*b));
}
// Slabs in the first two escarpments. The lower shelf climbs to the right,
// the back wall has a break at the central gully. Coordinates are along slope.
inline float rockLedges(float2 p){
    float x=p.x, s=p.y;
    float lo=1.1f-abs(s+1123.8f-.137f*(x-21.f)+.0058f*sq(x-25.f))*.132f;
    lo=min(lo,min((x+3.f)*.165f,(38.5f-x)*.62f));
    float tooth=min(1.f-abs(s+1125.f+.151f*(x-29.f))*.181f,1.f-abs(x-31.f+.386f*(s+1124.f))*.24f);
    float right=min(1.1f-abs(s+1121.f-.104f*(x-50.f))*.135f,(x-45.f+.187f*(s+1125.f))*.262f);
    float ux=x-.38f*(s+1088.f);
    float high=min(1.13f-abs(s+1087.f+.08f*x+.0021f*sq(x-39.f))*.083f,
                   min((ux-10.f)*.254f,(85.f-x)*.18f));
    high=min(high,max(.83f*abs(ux-25.8f)-1.46f,.092f*(-s-1078.1f)));
    high=min(high,max(.645f*abs(ux-47.1f)-.9f,.113f*(s+1094.5f)));
    float left=min(1.3f-abs(s+1056.f-.32f*(x+32.f))*.087f,1.26f-abs(x+29.f)*.059f);
    float spur=min(1.f-abs(s+1083.f-.17f*x)*.16f,1.16f-abs(x+5.f)*.109f);
    float bank=min(1.07f-abs(s+1083.1f-.35f*x)*.233f,1.26f-abs(x+12.41f)*.077f);
    float dome=1.16f-abs((s+1085.16f-.51f*x)*.113f)-abs(x+.72f)*.156f;
    float skirt=min(1.11f-abs(s+1128.f-.263f*(x-4.f))*.386f,1.14f-abs(x-6.f)*.142f);
    float far=min(1.29f-abs(s+1092.26f+.079f*x)*.414f,1.1f-abs(x-49.4f)*.082f);
    return max(max(max(lo,tooth),right),max(max(max(high,left),spur),max(max(bank,dome),max(skirt,far))));
}
// Profile of the exposed ledges directly below the station. The relief and
// material passes share these planes, including the joins buried by snow.
inline float summitLedges(float2 uv){
    float x=uv.x,s=uv.y;
    float a=min(1.08f-abs(x+14.13f+.393f*(s+35.f))*.258f,1.f-abs(s+35.67f-.13f*x)*.129f);
    float b=min(1.14f-abs(x-1.87f-.35f*(s+30.11f))*.197f,1.f-abs(s+31.61f-.27f*x)*.217f);
    float c=min(1.07f-abs(x+1.83f-.18f*(s+46.f))*.584f,1.f-abs(s+46.67f)*.196f);
    float d=min(1.09f-abs(x+13.67f-.23f*(s+49.f))*.123f,1.f-abs(s+48.34f-.067f*x)*.229f);
    float e=min(1.15f-abs(x-8.64f-.29f*(s+46.f))*.168f,1.f-abs(s+45.71f+.16f*x)*.156f);
    float f=min(1.2f-abs(x-14.f+.43f*(s+52.f))*.19f,1.f-abs(s+54.86f)*.128f);
    float h=min(1.26f-abs(x-35.6f-.16f*(s+45.f))*.112f,1.f-abs(s+43.43f+.13f*(x-37.f))*.207f);
    float j=min(1.04f-abs(x-34.6f+.14f*(s+50.f))*.16f,1.f-abs(s+50.75f-.164f*(x-37.f))*.351f);
    float k=min(1.31f-abs(x-35.34f+.07f*(s+58.f))*.084f,1.f-abs(s+56.42f+.066f*(x-36.f))*.222f);
    float l=min(1.18f-abs(x+5.34f-.47f*(s+59.f))*.064f,1.f-abs(s+58.42f+.042f*x)*.182f);
    float bed=max(max(max(a,b),max(c,d)),max(max(e,f),max(h,j)));
    float m=min(1.12f-abs(x-34.41f-.31f*(s+49.f))*.121f,1.f-abs(s+51.48f-.069f*x)*.562f);
    float n=min(1.21f-abs(x-2.61f+.24f*(s+25.f))*.441f,1.f-abs(s+26.f-.23f*x)*.44f);
    float p=min(1.12f-abs(x+13.02f-.36f*(s+27.f))*.238f,1.f-abs(s+26.9f+.17f*x)*.326f);
    return max(max(bed,max(k,l)),max(max(m,n),p));
}
inline float2 ridgeField(float2 xy,Volume vol){
    float x=xy.x,s=xy.y;
    float middle=ss(-1100.f,-775.f,s)*ss(-34.f,-260.f,s);
    float upper=ss(-225.f,-127.f,s);
    float plain=ss(-1128.f,-1138.f,s);
    float top=ss(-76.f,-8.f,s);
    float scale=10.f+48.f*middle+12.f*upper-13.f*top;
    float2 coord=xy;
    coord.y=s*.0192f+min(s+821.f,0.f)*.043f+max(162.f+s,0.f)*.0216f;
    coord.x=x/(scale*.8f+4.f);
    float3 warp=turbulence(vol,float3(coord/1.55f,37.4f));
    float change=ss(-1138.f,-1124.f,s)*ss(-2.f,-33.f,s);
    float bend=(scale*.281f*warp.x+.12f)*change;
    float p=s+bend;
    float height=profile(p)+ridgeShape(x,p,warp);
    float rough=strata(coord,1.f,vol);
    float broken=fbm(vol,float3(coord/float2(.92f,.53f),27),5,.561f);
    float cut=ss(-.22f,.14f,broken+.131f*rough+.068f);
    float rugged=1.f-.68f*ss(-1021.f,-900.f,s)*ss(-647.f,-793.f,s);
    float apron=ss(-1093.f,-1052.f,s)*ss(-835.f,-932.f,s);
    float amplitude=scale*(.045f+.111f*cut)*rugged*(1.f-.68f*apron);
    height+=change*amplitude*(rough+.37f*broken);
    float mass=ss(-1108.f,-965.f,s)*ss(-22.f,-117.f,s);
    float2 axis=rot(float2(x,s),-.41f);
    float3 weathering=turbulence(vol,float3(axis*.083f,16.41f));
    float end=ss(-972.f,-839.f,s)*ss(-666.f,-722.f,s);
    float2 formation=axis+weathering.xy*1.13f;
    float scales=1.f+.955f*mass;
    float folds=fbm(vol,float3(formation/(float2(3.1f,5.76f)*scales),53.87f),4,.55f);
    float rift=fbm(vol,float3(rot(formation,.79f)/float2(6.21f,17.f),2.62f),4);
    float spur=saturate(.83f+.35f*cut+.27f*rift);
    float face=ss(-.15f,.138f,folds+rift*.34f);
    float frost=g((s+672.f)/144.f)*ss(-40.f,81.f,x);
    float crackScale=max(.071f,1.f-.77f*end-.216f*frost-.631f*apron);
    float crust=.72f*folds+.39f*face+1.47f*rift;
    float2 split=rot(xy,.246f)+weathering.xy*.83f+warp.zy*1.07f;
    // These joints run down the fall line and expose broken panels at three scales.
    float shift=ss(-754.f,-588.f,s)*ss(-100.f,-330.f,s);
    float2 flute=float2(x-.33f*(s+573.f),s+573.f)*float2(.111f,.051f)+.092f*weathering.xy+.38f*warp.xy;
    float2 fine=split*float2(.72f,.604f)+.241f*weathering.yz;
    float slab=talus(flute,vol)*.82f+.41f*talus(rot(split,.6f)*float2(.28f,.27f),vol);
    slab+=talus(fine,vol)*.211f+talus(fine*2.71f,vol)*.066f;
    float brokenWall=ss(-.14f,.114f,.91f*rough+.94f*rift+.67f*broken);
    float joints=change*crackScale*(.154f+.934f*brokenWall)*(.91f+1.16f*mass);
    height+=.481f*joints*slab;
    height+=shift*(1.78f*ss(-.69f,.53f,rift)+.62f*slab)*(.43f+.54f*brokenWall);
    height+=change*crackScale*(.131f+.47f*cut)*scales*crust*spur;
    height+=change*strata(xy,3.6f,vol)*(.073f+.28f*cut)*crackScale;
    height+=change*ss(-61.f,-29.f,s)*ss(24.f,12.f,s)*(.71f*rift+.71f*crust);
    height-=1.65f*g((s+1119.f)/11.f)*ss(17.f,-8.f,x);
    height+=3.8f*g((s+1086.f)/14.f)*g((x-32.f)/21.f)+2.03f*g((s+1119.f)/6.f)*g((x-29.f)/17.f);
    height+=.053f*plain*broken;
    // Three eroded fingers, separated by snow-filled gullies, climb to the
    // crosswind ridge. Suppress small relief in the troughs.
    float knife=ss(-669.f,-588.f,s)*ss(-478.f,-514.f,s);
    float icefall=x-.43f*(s+552.f)+5.36f*warp.x+1.4f*rift;
    height+=knife*(16.f*g((icefall+46.f)/10.f)-13.f*g((icefall+24.f)/9.8f)
                  +9.f*g((icefall+4.f)/9.24f)-12.f*g((icefall-33.f)/12.4f)
                  -6.21f*ss(-80.f,-138.f,x));
    height+=g((s+1123.f)/4.22f)*g((x-27.f)/15.f)*(1.53f*crust+.73f*slab);
    height+=g((s+1091.f)/8.94f)*(1.16f*crust+1.14f*slab);
    float apronX=x-4.82f*warp.x;
    float hump=g((s+1120.f-.045f*apronX)/6.43f);
    height+=hump*(-.32f*g((apronX-14.f)/12.f)+1.52f*g((x-38.f)/7.1f)+.923f*g((x-52.f)/6.59f)+.48f*slab);
    float wall=g((s+1092.f+1.46f*rift)/8.1f);
    height+=wall*(-.139f*x+2.57f*ss(.2f,-.13f,broken)+.94f*slab)*g((x-38.f)/37.f);
    height-=1.36f*g((x+5.f)/21.f)*g((s+1083.f)/34.f);
    height+=4.02f*g((x+16.f)/11.f)*g((s+1088.f+5.2f*warp.x)/12.6f);
    height+=.621f*g((s+1134.f)/4.7f)*ss(.06f,.41f,rift+.6f*rough);
    height+=.282f*ss(-1149.f,-1138.f,s)*ss(-1125.f,-1132.f,s)*talus(split*.49f,vol);
    height-=6.35f*apron*g((x-8.f)/33.f);
    height+=4.8f*g((s+1121.f)/5.1f)*g((x-56.f)/6.5f);
    height-=1.48f*g((s+1118.f)/11.f)*g((x-31.f)/23.5f);
    height+=5.72f*g((s+1080.f-.13f*x)/13.5f)*g((x-63.f)/15.42f);
    height+=8.3f*g((x-61.f)/14.f)*g((s+1026.f)/16.f);
    height+=5.22f*ss(-37.f,-23.f,x)*ss(-1.f,-16.f,x)*g((s+1046.f)/69.f);
    float scarp=ss(-1141.f,-1132.f,s)*ss(-1024.f,-1052.f,s);
    if(scarp>0.f){
        float2 edge=xy+1.91f*weathering.xy+1.74f*warp.yz+.12f*slab;
        float ledge=rockLedges(edge);
        float stone=ss(.031f,.707f,ledge+.49f*rift+.61f*folds);
        float snowPlane=profile(s)+ridgeShape(x,s,float3(0));
        snowPlane+=2.16f*g((s+1086.f)/13.4f)*g((x-36.f)/22.f)-1.71f*g((s+1118.f)/10.1f)*g((x-27.f)/32.5f);
        snowPlane+=5.1f*g((s+1122.f)/6.91f)*g((x-57.f)/9.34f);
        snowPlane+=10.91f*g((s+1053.f-.23f*x)/13.67f)*g((x+29.f)/27.9f);
        snowPlane+=4.1f*g((s+1079.f)/12.f)*g((x+4.f)/13.5f);
        float buttress=x-.234f*(s+1087.f)+.46f*rift;
        snowPlane+=g((s+1089.f)/11.f)*(3.38f*ss(3.84f,.17f,abs(buttress-37.14f))
                  -2.63f*ss(2.71f,.1f,abs(buttress-39.f))+2.74f*ss(3.21f,.32f,abs(buttress-49.62f))
                  +2.68f*ss(7.83f,1.05f,abs(buttress-16.5f))+.049f*clamp(x-45.f,-16.f,17.f));
        snowPlane+=g((s+1123.f)/7.f)*(1.27f*ss(5.f,.19f,abs(x+.44f*(s+1123.f)-28.2f))
                  +1.4f*ss(3.24f,.27f,abs(x-.53f*(s+1124.f)-34.25f)));
        float2 joint=float2(x-.42f*(s+1090.f),s)*float2(.246f,.161f)+.092f*weathering.xy;
        float plates=talus(joint,vol)+.51f*talus(joint*float2(2.7f,3.4f),vol);
        float recessed=ss(.064f,.22f,abs(plates-.09f));
        float stoneRise=1.45f*stone+stone*(1.27f*plates+.37f*rift+.12f*rough+.212f*recessed);
        height=mix(height,snowPlane+.63f*broken+stoneRise,scarp*(.857f-.217f*stone));
    }
    float close=ss(-183.f,-91.f,s)*ss(-3.f,-29.f,s);
    float2 fracture=float2(x,s*.78f)+2.91f*weathering.yx;
    float j=fbm(vol,float3(fracture.x*.198f,fracture.y*.11f,34),4);
    float cornice=ss(-.13f,.14f,j+.62f*broken-.08f);
    height+=close*(.844f*cornice+1.67f*j+.721f*rift);
    height-=3.66f*close*g((x+14.f)/17.f);
    height-=1.53f*ss(-99.f,-49.f,s)*ss(-3.f,-19.f,s);
    float control=saturate(rugged*(.16f+.22f*cut+.48f*brokenWall+.26f*rough+.21f*face+.14f*rift));
    control*=1.f-.76f*apron;
    float spall=ss(-1142.f,-1134.f,s)*ss(-1079.f,-1097.f,s);
    control+=.25f*wall+.16f*spall*ss(.04f,.39f,rough);
    float crown=ss(-176.f,-77.f,s)*ss(6.f,-9.f,s);
    float strut=x-.24f*(s+63.f)-6.6f*warp.z;
    height+=crown*(2.7f*g((strut+19.f)/14.1f)+3.77f*g((strut-4.f)/6.98f)
          -11.3f*g((strut-22.f)/8.94f)+4.1f*g((strut-68.f)/14.24f)
          -8.86f*g((strut-53.f)/12.f)+5.3f*g((strut-87.f)/9.34f));
    height+=crown*(.831f*slab+.47f*crust)*(.45f+.51f*brokenWall);
    height+=crown*(-2.2f*g((x+9.f)/27.f)+3.53f*g((x-34.f)/17.f));
    height+=ss(-38.f,-13.f,s)*ss(44.f,25.f,s)*(2.04f*rough+.39f*slab+1.2f*rift)*ss(6.f,18.f,abs(x-3.94f));
    // The crest flattens out under the instrument ring.
    float pad=ss(-17.f,-5.f,s)*ss(15.f,5.f,s)*ss(18.f,8.f,abs(x-3.94f));
    height+=ss(-91.f,-57.f,s)*ss(6.f,-17.f,s)*(-2.63f*g((x-84.f)/26.f)+6.83f*g((x+18.f)/21.f)
             +2.36f*ss(.008f,.12f,folds+.42f*broken)*g((x-44.f)/66.f));
    float summit=(.021f-.666667f*s)+.49f*broken;
    height=mix(height,summit,pad);
    float valley=ss(11.f,24.f,x)*ss(37.f,29.f,x)*ss(-62.f,-19.f,s);
    height-=3.1f*valley;
    height-=4.6f*ss(-35.f,-9.f,s)*ss(19.f,11.f,s)*ss(17.f,39.f,abs(x-2.f));
    height+=4.78f*ss(-46.f,-22.f,s)*ss(6.f,-10.f,s)*g((x-73.f)/18.f);
    height-=ss(-14.f,27.f,s)*ss(24.f,83.f,abs(x))*6.1f;
    control*=1.f-max(plain,pad)*.98f;
    float south=ss(-11.f,-32.f,x)*ss(-1147.f,-1129.f,s)*ss(-1084.f,-1102.f,s);
    height=mix(height,(-647.1f-sa*s)/ca+1.72f*broken,south);
    float crossRoad=s+944.61f-.259727f*x;
    float road=ss(39.7f,4.91f,abs(crossRoad))*ss(-128.f,-78.f,x)*ss(188.f,111.f,x);
    height=mix(height,(-613.11f+.2537f*x-sa*s)/ca,road);
    height+=4.57f*g((x-50.f)/37.f)*g((crossRoad+39.f)/12.76f)+3.41f*g((x+74.f)/26.f)*g((crossRoad-37.f)/16.f);
    height+=g((s+852.f-.17f*x)/21.3f)*g((x+84.f)/38.4f)*(6.49f+2.81f*rough+1.79f*crust+1.23f*slab);
    height+=g((s+813.f-.26f*x)/19.f)*g((x-21.f)/16.78f)*(6.71f+2.11f*rough+2.33f*slab);
    height+=ss(-1066.f,-1019.f,s)*ss(-808.f,-904.f,s)*ss(5.f,17.f,abs(crossRoad))
        *(1.23f*rough+.219f*crust+5.81f*g((x-39.f-.161f*crossRoad)/16.63f)*g((crossRoad+34.f)/12.6f));
    height+=ss(-1042.f,-1012.f,s)*ss(-911.f,-984.f,s)*ss(-10.f,-22.f,crossRoad)
           *(3.92f*ss(.11f,.31f,folds+.52f*rift)+.84f*slab);
    // The windward face of the glacier is buried in fine blue ice.
    float glacier=ss(-788.f,-684.f,s)*ss(-507.f,-582.f,s);
    float3 rip=turbulence(vol,float3(x*.034f,s*.021f,51.7f));
    float fluteX=x-.381f*(s+591.f)+1.51f*rip.x+.31f*crust;
    float relief=ss(-692.f,-611.f,s)*ss(-516.f,-556.f,s);
    float line=s+.18f*x+7.04f*rip.y+3.47f*rough+1.79f*slab;
    float iceWall=-159.2f+.093f*clamp(x,-145.f,83.f)+.25f*rough+.29f*rift;
    float3 chisel=float3(fluteX*.048f,line*.018f,10.1f);
    float wide=fbm(vol,chisel,4,.51f);
    float face1=21.5f-.815f*abs(fluteX+37.f)-.346f*abs(line+578.f);
    float face2=17.2f-.901f*abs(fluteX+3.f)-.269f*abs(line+593.f);
    float face3=9.f-.92f*abs(fluteX-21.6f)-.071f*abs(line+582.f);
    float wing=11.4f-abs(x-66.f-4.f*rip.x)*.301f-abs(line+611.f)*.361f;
    float divide=17.f-abs(fluteX+94.f)*.426f-abs(line+547.f)*.31f;
    float hills=max(max(face1,face2),max(face3,max(wing,divide)));
    iceWall+=max(-6.f,hills)+4.74f*wide+.51f*talus(chisel.xy*.95f+.21f*rip.yz+.086f*crust,vol);
    iceWall+=ss(-707.f,-635.f,line)*ss(-494.f,-561.f,line)*
            (8.41f+3.44f*ss(-.34f,.34f,wide)+.48f*slab+.82f*crust);
    iceWall+=6.79f*ss(-636.f,-718.f,line)+4.32f*g((line+560.f)/27.f);
    height=mix(height,iceWall,glacier*.919f);
    height-=9.1f*g((s+596.f)/42.f)*ss(49.f,118.f,x);
    height+=relief*g((x-39.f)/126.f)*(.16f*slab+.099f*rough);
    float valleyLip=ss(-785.f,-711.f,s)*ss(-512.f,-560.f,s)*ss(93.f,176.f,x);
    height-=valleyLip*(9.f+height*.032f);
    height-=5.11f*g((s+546.f)/26.1f)*g((x+42.f)/47.1f);
    float crossing=ss(-1062.f,-1039.f,s)*ss(-981.f,-1003.f,s);
    height+=crossing*(4.71f*g((x-30.f)/6.6f)*g((s+1027.f)/5.72f)
              +4.f*g((x+33.f)/19.f)*g((s+1013.f-.361f*x)/6.34f));
    float summitFace=ss(-131.f,-75.f,s)*ss(-8.1f,-18.f,s);
    height-=summitFace*(6.96f*g((x+12.5f)/25.f)+3.48f*g((x-13.f)/12.6f));
    height-=ss(-32.f,-18.f,s)*ss(-5.f,-14.f,s)*3.4f*g((x+1.8f)/18.f);
    height+=g((s+36.f)/16.4f)*g((x-77.f)/20.f)*6.5f;
    float finger=g((s+837.f-.231f*x)/10.f);
    height+=finger*(5.3f*g((x-24.f)/7.84f)+4.31f*g((x-42.f)/6.69f)+4.87f*g((x-58.f)/6.98f));
    // The sloping shoulders either side of the station recede unevenly.
    height+=ss(-107.f,-64.f,s)*ss(-12.f,-28.f,s)*
          (1.36f*g((x+27.f)/16.5f)-4.38f*g((x-22.f)/8.61f)-4.81f*g((x-38.f)/9.9f)
           +3.76f*g((x-68.4f)/11.f)-3.2f*g((x-81.f)/8.91f)+1.87f*crust);
    height-=g((s+47.f)/28.61f)*g((x+5.f)/21.61f)*1.76f;
    height+=g((s+1055.f-.24f*(x+29.f))/10.42f)*g((x+31.f)/22.7f)*4.41f;
    height+=g((s+1133.f)/3.64f)*g((x-8.81f)/6.4f)*(.93f+1.21f*slab+.71f*crust+.936f*rough);
    // Upper buttress and broken shale above the convoy.
    float shoulder=g((s+1086.16f-.32f*x+1.36f*rift)/7.8f)*g((x+12.f)/18.2f);
    height+=shoulder*(3.266f+.92f*rough+.87f*slab);
    height-=g((s+1081.1f)/8.4f)*g((x-32.f)/10.81f)*2.58f;
    height+=g((s+1092.1f)/11.3f)*g((x-44.24f)/14.7f)*(1.37f-.69f*slab);
    height+=g((s+1132.6f)/3.37f)*g((x-8.21f)/4.79f)*(2.26f+.618f*slab+.541f*rift);
    height+=g((s+1121.f)/6.71f)*g((x-15.43f)/11.32f)*(1.28f+.668f*slab);
    height-=g((s+1120.f)/4.62f)*g((x-37.64f)/4.31f)*1.24f;
    float back=g((s+861.f-.11f*x)/43.1f)*g((x+97.f)/55.f);
    height+=back*(6.45f+3.19f*rough+1.72f*crust)*ss(4.f,67.f,abs(crossRoad));
    height+=g((s+1122.14f-.29f*x)/4.39f)*g((x-3.f)/8.f)*(1.33f+1.07f*slab+.36f*crust);
    float sill=g((s+1125.71f-.18f*(x+1.f)+.913f*rift)/3.55f)*g((x-6.f)/10.12f);
    height+=sill*(3.61f+.617f*rough+1.19f*slab+.221f*crust);
    float cairn=g((s+1028.11f)/4.63f)*g((x-30.39f)/5.46f);
    height+=cairn*(1.29f+1.07f*rough+1.84f*slab);
    height+=g((s+1093.82f-.331f*x)/7.16f)*g((x+14.1f)/13.22f)*(.543f+.461f*slab);
    float steppe=ss(-1141.f,-1127.f,s)*ss(-1093.f,-1108.f,s)*ss(6.f,-7.f,x);
    height+=steppe*(.47f*rough+.41f*slab+.12f*crust+
        2.76f*g((s+1119.84f-.23f*x)/5.16f)*g((x+13.2f)/13.78f));
    float backWall=ss(-989.f,-918.f,s)*ss(-791.f,-863.f,s)*ss(18.f,-57.f,x);
    height+=backWall*(3.7f+3.17f*rough+2.61f*slab+2.4f*rift);
    float splitRock=ss(-1077.f,-1052.f,s)*ss(-988.f,-1007.f,s);
    height-=splitRock*ss(17.f,-19.f,x)*g((s+1029.f-.38f*x)/17.f)*(5.61f+1.23f*slab);
    float scar=g((s+1028.41f-.351f*(x-28.6f))/3.21f)*g((x-28.83f)/4.36f);
    height+=scar*(2.84f+.917f*slab+.514f*crust);
    // A low serac in front of the high ice wall and a separate rock face
    // folded towards the right. The hanging ice ends along a broken contour.
    float serac=ss(-689.f,-628.f,s)*ss(-531.f,-573.f,s);
    float chiselS=s+.278f*x+.93f*slab+4.12f*rough+3.46f*warp.z;
    float capX=x+.102f*(s+602.f)+4.1f*rift+2.61f*rough;
    float faceRaise=ss(-658.f,-624.f,chiselS)*ss(-579.f,-600.f,chiselS);
    float overhang=ss(-643.f,-617.f,chiselS)*ss(-599.f,-612.f,chiselS);
    height+=serac*(3.76f*rough+.82f*slab+.93f*crust);
    height+=serac*(g((capX+34.7f)/14.2f)*(4.2f+7.71f*ss(-666.f,-645.f,s))
           -g((capX+14.8f)/6.45f)*6.77f+3.74f*g((capX-9.04f)/14.28f));
    height+=g((x-74.f)/28.f)*(12.74f*faceRaise-5.4f*overhang+7.62f*g((chiselS+612.f)/11.f));
    height+=g((x-51.6f)/11.3f)*g((s+585.f)/16.8f)*(9.1f+1.43f*crust);
    height-=g((s+637.f-.22f*x)/15.1f)*g((x+93.f)/48.5f)*9.8f;
    height+=5.1f*g((s+559.f+.21f*x)/9.7f)*g((x-33.f)/78.f)*(.59f+rough+.27f*crust);
    float faceRidge=ss(-493.f,-395.f,s)*ss(-78.f,-144.f,s);
    float rib=x+.129f*(s+291.f)+7.71f*rough+6.1f*warp.x;
    height+=faceRidge*(5.61f*g((rib-49.71f)/11.41f)-6.44f*g((rib-54.32f)/5.31f)
        -4.59f*g((rib+29.31f)/4.11f)+8.22f*g((rib+85.9f)/14.71f)+6.49f*g((rib-111.f)/19.81f));
    height+=g((s+1134.f-.25f*(x-7.8f))/2.31f)*g((x-7.73f)/3.8f)*(2.1f+1.53f*crust+.34f*slab);
    height-=serac*g((capX+35.7f)/13.2f)*7.83f;
    float tongue=ss(-695.f,-624.f,s)*ss(-513.f,-572.f,s)*ss(-95.f,-54.f,x)*ss(128.f,87.f,x);
    height+=tongue*(1.91f*rift+1.68f*rough+1.176f*slab+.893f*crust);
    float scarX=x-.41f*(s+642.f)+5.3f*warp.y;
    height-=g((scarX-18.f)/5.31f)*g((s+625.f)/21.f)*7.82f;
    height-=g((s+651.41f-.07f*x+2.12f*rough)/1.68f)*g((x+33.f)/32.f)*2.21f;
    height+=g((s+625.f+.23f*x+.76f*slab+3.17f*warp.x)/5.35f)*g((x-86.1f)/16.38f)*(4.3f+1.43f*slab);
    float summitZone=ss(-87.f,-44.f,s)*ss(24.f,5.f,s);
    float safety=ss(6.83f,14.76f,abs(x-3.94f))+.98f*ss(-6.f,-14.42f,s);
    float crownS=s+.133f*x+1.08f*rough;
    float roll=g((crownS+13.2f)/15.39f);
    float crest=2.78f*g((x+9.1f)/10.97f)-2.19f*g((x-13.51f)/6.77f)
        +5.51f*g((x-27.66f)/10.31f)-5.91f*g((x-51.2f)/22.7f)-3.67f*g((x+31.41f)/11.8f);
    height+=summitZone*saturate(safety)*roll*(crest+.411f*rough+.196f*slab);
    height+=g((s+49.36f)/24.f)*g((x-21.32f)/11.76f)*(7.66f+1.14f*slab);
    height-=g((s+26.11f)/14.71f)*g((x+23.49f)/8.86f)*6.11f;
    height-=g((x-71.02f)/18.41f)*g((s+29.17f)/21.67f)*4.26f;
    float terrace=g((s+23.8f+2.04f*warp.z)/5.11f)*ss(16.f,5.f,abs(x+4.f));
    height-=terrace*(2.71f-1.17f*rough);
    // The station stands on a rounded cornice. The crest is a continuous
    // shoulder, undercut by schist shelves with a deep snow chute to the east.
    float crownWeight=ss(-127.f,-64.f,s)*ss(24.f,7.f,s)*ss(141.f,76.f,abs(x));
    if(crownWeight>0.f){
        float e=x-.104f*(s+38.f)+1.91f*warp.z+1.11f*rift;
        float draped=9.76f*g((s+26.73f)/20.72f)+5.83f*g((s+44.3f)/13.61f);
        float table=profile(s)+draped-4.77f*g((s+20.f)/27.f);
        float width=g((s+39.1f)/69.72f);
        table+=width*(.36f-9.98f*g((e-24.13f)/11.75f)+2.32f*g((e-47.3f)/13.06f)
             -6.34f*g((e-56.1f)/9.3f)-3.03f*g((e-7.33f)/9.1f)+1.61f*g((e+14.3f)/9.21f)
             -9.61f*g((e+38.4f)/21.87f)-15.77f*ss(-14.f,-64.f,x));
        float pitch=s+.197f*e+1.8f*rift+2.8f*warp.y;
        float ledge=g((pitch+43.91f)/7.1f)*(4.17f*g((e+13.f)/11.82f)+2.79f*g((e-5.1f)/9.45f))
             +g((pitch+67.1f)/9.1f)*g((e-40.16f)/19.1f)*6.61f
             -4.12f*g((e-3.61f)/4.12f)*g((pitch+44.f)/9.6f);
        float planar=talus(float2(e*.092f,pitch*.067f)+.117f*weathering.xz,vol);
        float rock=ss(-.006f,.293f,broken+.51f*rift+.18f*slab);
        table+=ledge+(.44f+1.68f*rock)*(.85f*slab+1.3f*planar+2.12f*rift+.594f*rough);
        table-=.198f*max(0.f,x-70.f)+.24f*max(0.f,-x-39.f);
        table-=g((e-23.75f)/6.61f)*ss(-16.f,-52.f,s)*5.52f;
        float fill=ss(-68.f,-38.f,s)*ss(91.f,47.f,abs(x));
        float crestH=-.666667f*s-.138f*max(0.f,-s-7.f)-.006f*sq(min(0.f,s+8.f));
        crestH-=.086f*max(0.f,abs(x+2.1f)-9.f);
        crestH-=4.77f*g((e-27.2f)/12.1f)+.571f*ss(-18.f,-5.f,s);
        crestH+=(.336f*rough+.327f*crust+.27f*slab)*ss(-4.f,-21.f,s);
        table=mix(table,crestH,fill*ss(-37.2f,-16.f,s));
        table=min(table,-.667f*s+1.46f+4.78f*ss(19.f,41.f,x));
        float2 leads=float2(x-.33f*(s+31.f),s+.091f*x)+.36f*weathering.yz+.625f*warp.xy+.36f*slab;
        float A=min(1.f-abs(leads.y+28.1f)*.149f,1.f-abs(leads.x-2.9f)*.073f);
        float B=min(1.2f-abs(leads.y+31.2f+.217f*leads.x)*.156f,1.f-abs(leads.x+18.61f)*.145f);
        float C=min(1.f-abs(leads.y+45.22f-.121f*leads.x)*.117f,1.f-abs(leads.x-39.f)*.076f);
        float D=min(1.f-abs(leads.y+48.f+.19f*leads.x)*.124f,1.f-abs(leads.x+4.3f)*.051f);
        float E=min(1.f-abs(leads.y+53.5f)*.127f,1.f-abs(leads.x-40.7f)*.092f);
        float shelfMask=ss(.017f,.686f,max(max(A,B),max(C,max(D,E)))+.164f*crust+.221f*slab);
        float pieces=talus(leads*float2(.194f,.224f),vol)+.7f*talus(leads*float2(.493f,.458f),vol);
        float brokenEdge=ss(-14.f,-27.f,s)*ss(-113.f,-83.f,s);
        float cracks=ss(-.01f,.39f,rift+.71f*rough+.182f*slab+.31f*pieces+.193f*broken);
        table+=brokenEdge*((.391f+cracks*.993f)*(.361f*slab+.576f*pieces+.733f*crust+.661f*rough)
               +shelfMask*(1.48f+.926f*pieces+.364f*rough-.118f*crust));
        table-=g((x-21.61f+.34f*(s+31.f))/4.32f)*g((s+46.f)/18.f)*4.13f;
        table-=g((x+7.26f+.341f*(s+54.f))/4.57f)*g((s+34.f)/14.14f)*3.13f;
        table+=ss(-3.f,-21.f,s)*ss(-32.f,-19.f,s)*(1.01f*crust+.37f*pieces+.382f*broken);
        table-=1.28f*g((s+29.f)/11.81f)+2.68f*g((s+12.f)/16.1f)*ss(6.21f,33.f,abs(x-3.94f));
        table-=3.43f*g((x+19.6f)/8.3f)*g((s+25.f)/17.16f);
        float ceiling=-.281f*s+2.11f+.43f*slab+.47f*rift-.219f*pieces;
        float restricted=ss(-63.f,-38.f,s)*ss(-8.f,-21.f,s);
        table-=restricted*max(0.f,table-ceiling)*.966f;
        table-=g((s+32.f)/15.81f)*g((x-2.38f)/23.12f)*2.47f;
        table-=2.4f*g((s+29.f)/21.86f)*ss(16.f,26.f,x);
        table+=.747f*g((s+9.77f)/5.18f)*ss(6.2f,13.42f,abs(x-3.94f))*(slab+1.44f*crust+.821f*pieces);
        float2 ledgeUV=float2(x,s)+1.87f*weathering.zy+1.08f*warp.xy+.32f*float2(rough,slab);
        float outcrops=ss(-.17f,.73f,summitLedges(ledgeUV)+.34f*rift+.21f*pieces);
        table+=outcrops*(.963f+.571f*rough+.388f*pieces+.369f*crust);
        table-=g((x-34.94f)/6.11f)*g((s+39.1f)/12.22f)*4.36f;
        table-=g((x+16.11f)/9.81f)*g((s+35.f)/12.1f)*3.02f;
        table+=g((x-49.61f)/7.27f)*g((s+31.1f)/12.65f)*(4.02f+.75f*rough);
        table+=g((x-17.41f)/8.53f)*g((s+26.7f)/12.8f)*(1.86f+.741f*slab);
        table-=g((x-6.41f)/6.11f)*g((s+26.41f)/11.71f)*2.43f;
        table-=g((x-22.89f)/5.31f)*g((s+11.f)/13.9f)*(1.06f+.83f*slab);
        table+=g((x+6.21f)/7.66f)*g((s+20.31f)/4.81f)*(.74f+.57f*rough-.396f*slab);
        float rimcore=ss(5.81f,10.61f,abs(x-3.94f))*ss(-27.f,-14.f,s)*ss(12.f,4.8f,s);
        table+=rimcore*(g((x-13.22f)/2.47f)*2.66f+g((x+4.16f)/2.21f)*1.07f+1.012f*crust+.571f*pieces);
        table-=ss(-64.f,-46.f,s)*ss(-7.f,-28.f,s)*g((x+5.98f)/11.79f)*.31f;
        table+=g((x-23.f)/9.76f)*g((s+37.12f)/22.86f)*4.29f;
        table+=ss(-26.f,-8.f,s)*ss(9.f,1.f,s)*(.42f*rough+.631f*slab+.17f*crust)*ss(6.7f,9.3f,abs(x-3.94f));
        table-=g((x-13.72f)/7.7f)*g((s+29.8f)/10.53f)*4.81f;
        table-=g((x-35.51f)/9.14f)*g((s+35.4f)/9.54f)*5.23f;
        table-=g((x+29.f)/15.71f)*g((s+33.2f)/18.38f)*6.68f;
        float eastRim=ss(44.f,62.f,x)*ss(-93.f,-64.f,s)*ss(-9.f,-26.f,s);
        table+=eastRim*(4.5f*g((x-68.f)/8.11f)-9.1f*g((x-77.7f)/9.29f)+5.73f*g((x-91.f)/9.86f)
              -3.64f*g((s+54.14f+.119f*x)/6.27f)+3.82f*rift+2.39f*slab+1.78f*crust);
        table-=3.21f*g((x-40.6f)/7.12f)*g((s+33.f)/22.f);
        table-=g((x-12.24f)/6.67f)*g((s+23.93f)/13.61f)*1.67f;
        table=mix(table,summit,pad);
        control=mix(control,.13f+.55f*shelfMask+.274f*cracks,crownWeight);
        height=mix(height,table,.946f*crownWeight);
    }
    if(s< -1061.f && s> -1148.f){
        float farSaddle=g((s+1086.f)/8.18f);
        height+=2.13f*farSaddle*g((x-27.6f)/8.13f);
        height+=1.42f*g((s+1094.f-.063f*x)/4.71f)*g((x-45.f)/14.46f);
        height+=3.68f*g((s+1086.f-.04f*x)/6.41f)*g((x-71.6f)/11.9f);
        height-=2.07f*g((s+1125.1f)/6.73f)*g((x-12.4f)/5.3f);
        height+=2.12f*g((s+1121.41f+.163f*(x-29.f))/4.74f)*g((x-26.f)/10.67f);
        float baseSnow=ss(-1118.f,-1129.9f,s)*ss(-1144.f,-1138.f,s)*ss(-4.f,4.f,x)*ss(19.f,12.1f,x);
        float buried=(-648.73f-sa*s)/ca;
        buried+=1.71f*g((s+1133.41f-.311f*(x-8.f))/2.89f)*g((x-7.31f)/6.21f)+.51f*rough+.34f*crust+.54f*slab;
        height=mix(height,buried,.923f*baseSnow);
        height+=1.94f*g((s+1062.f-.231f*(x+31.f))/9.4f)*g((x+33.f)/21.f);
        height-=3.1f*g((s+1071.f)/10.f)*g((x+32.f)/10.f);
        height+=1.37f*g((s+1090.74f-.113f*x)/3.21f)*g((x+3.6f)/5.66f);
        height+=1.29f*g((s+1097.83f-.38f*(x+6.f))/1.87f)*g((x+6.f)/15.f);
        height+=g((s+1124.9f-.429f*(x+12.f))/3.36f)*g((x+5.f)/16.91f)*(.66f+.41f*slab+.281f*crust);
    }
    // The hanging glacier bows towards the camera. Geological joints cross
    // several strata, while the snow between the two ice falls stays smooth.
    if(s> -877.f && s< -681.f){
        float shoulder=ss(-877.f,-826.f,s)*ss(-681.f,-734.f,s)*ss(-49.f,17.f,x);
        height+=shoulder*(-6.4f*g((s+736.f+.047f*x)/33.1f)+2.38f*rough+1.93f*rift+.471f*slab);
        height+=g((s+842.3f-.09f*x)/7.24f)*g((x-28.f)/25.f)*(3.66f+1.71f*rough+.63f*slab);
    }
    if(s> -516.f && s<18.f && abs(x)<326.f){
        // Two snow caps on either side of the station gully. Intersect coarse
        // bedding planes with joints and let the surface wind round the edges.
        float span=ss(-516.f,-440.f,s)*ss(18.f,7.9f,s)*ss(326.f,219.f,abs(x));
        float close=ss(-119.f,-55.f,s);
        float2 rise=float2(x,s)+(.43f+1.51f*(1.f-close))*(.65f*weathering.xy+.78f*warp.zx+.71f*rift);
        float track=upperMass(rise);
        float surge=ss(-128.f,-69.f,s)*ss(-11.f,-34.f,s);
        float u=rise.x+.391f*rough,v=rise.y+.46f*rift;
        float loam=ss(-.194f,.174f,rough+.44f*rift+.063f*crust);
        float cleavage=ss(.061f,.007f,seam((u-.296f*v+2.91f*rift+2.16f*rough+7.61f*warp.x)/16.6f));
        float bedding=ss(.15f,.027f,seam((v-.113f*u+.51f*slab+.72f*rough+1.41f*warp.y)/7.9f));
        float seam1=u-25.3f-.083f*(v+51.f);
        float scarp=ss(-193.f,-99.f,s)*ss(1.f,-21.f,s);
        float bands=slab*.82f+rift*1.31f+rough*.51f+crust*.29f-.63f*cleavage-.43f*bedding;
        track+=bands*(.441f+.73f*(1.f-close))*(.48f+loam)*ss(-5.f,-24.f,s);
        track-=scarp*(4.41f*g(seam1/6.81f)+2.56f*g((seam1-9.8f)/3.f));
        track+=surge*(3.11f*g((u+14.4f)/5.4f)-2.23f*g((u+5.4f)/3.12f)+2.39f*g((u-11.f)/5.6f));
        track+=surge*(1.1f*max(0.f,2.34f-abs(v+46.1f+.137f*u)*.82f)-.83f*rift);
        float west=ss(-269.f,-128.f,s)*ss(-40.f,-95.f,s);
        track+=west*(1.81f*rift+.771f*slab+1.6f*rough-.62f*cleavage);
        float cleft=g((v+309.f)/137.f)*g((u+63.f)/171.f);
        track+=cleft*(.67f*slab+.79f*rift+.73f*crust-.54f*cleavage-.6f*bedding);
        float east=ss(121.f,175.f,x)*ss(237.f,192.f,x)*ss(-111.f,-28.f,s)*ss(7.f,-16.f,s);
        track+=east*(max(0.f,31.f-.967f*abs(u-166.f+.473f*(v+41.f))-.89f*abs(v+42.f))+.83f*slab);
        float edge=ss(-83.f,-47.f,s)*ss(14.f,-2.f,s);
        float northeast=ss(24.f,54.f,x)*ss(147.f,89.f,x);
        float ridges=ss(-144.f,-77.f,s)*ss(13.2f,1.f,s)*ss(-63.f,-25.f,x)*ss(119.f,74.f,x);
        // Buttresses are shallow near the top. Fracture spacing decreases
        // further down, over the dark shale.
        float2 p=float2(u,v)+float2(1.3f*rift,1.34f*rough);
        float3 cell=float3(p*.134f,37.f);
        float broken=fbm(vol,cell,4,.539f);
        float skirt=ss(-7.f,-23.f,s);
        float blocks=talus(p*float2(.154f,.19f),vol)+.58f*talus(p*float2(.389f,.411f),vol);
        float terraces=ss(.041f,.296f,broken+.32f*rift+.23f*rough+.28f*blocks);
        track+=ridges*(.21f+.91f*skirt)*(2.86f*broken+1.6f*blocks+1.91f*terraces+1.64f*rift-.81f);
        track+=edge*northeast*(4.11f*g((v+12.1f)/14.16f)+1.8f*slab+2.34f*rough+1.31f*blocks+1.84f*rift);
        track+=edge*max(0.f,4.79f-.351f*abs(v+17.f)-.77f*abs(u-81.9f));
        track-=edge*g((u-29.1f+.14f*v)/9.46f)*(7.33f+1.71f*rift);
        track-=edge*g((u-103.f)/23.f)*(1.51f-2.41f*rough);
        track-=ss(-102.f,-47.f,s)*ss(34.f,18.f,s)*ss(17.f,46.f,x)*ss(193.f,129.f,x)*g((s-3.83f)/7.56f)*5.41f;
        track+=ridges*g((u+5.7f)/19.4f)*g((v+46.f)/15.23f)*(.89f*terraces+2.74f*rough+1.36f*slab);
        track+=ridges*g((u-4.2f)/19.11f)*g((v+29.4f)/9.65f)*(1.68f+.367f*slab);
        track+=ridges*max(0.f,4.81f-abs(p.x-(-1.3f+.24f*(v+47.f)))*1.79f-.57f*abs(p.y+47.2f));
        track-=edge*ss(5.f,-18.f,x)*g((x+18.f)/22.f)*2.1f;
        track-=ss(-31.f,-79.f,x)*ss(-175.f,-134.f,s)*ss(18.f,-3.f,s)*(.131f*abs(x)+4.72f-6.3f*rift);
        track-=g((s+30.17f)/13.81f)*ss(9.f,-8.f,x)*ss(-43.f,-27.f,x)*4.41f;
        track-=g((s+14.f)/11.f)*g((x+14.f)/13.f)*3.71f;
        float highGate=ss(-241.f,-141.f,s)*ss(12.f,-9.f,s);
        float throat=ss(59.f,82.f,x)*ss(139.f,103.f,x);
        track-=highGate*throat*(10.16f-4.5f*broken+4.38f*rough-3.76f*warp.x);
        track-=highGate*g((u-75.8f-.21f*v)/6.71f)*g((v+31.7f)/22.81f)*(6.1f+3.16f*rift);
        track+=highGate*g((u-68.2f+.121f*v)/8.31f)*g((v+24.31f)/22.01f)*(6.51f+1.14f*rough);
        track+=highGate*g((u-43.f+.097f*v)/14.f)*g((v+34.f)/12.f)*(7.6f+1.71f*rift);
        track+=highGate*g((u-57.f+.218f*v)/10.f)*g((v+53.f)/7.31f)*(7.1f+1.31f*rift);
        track-=ss(85.f,151.f,x)*ss(-232.f,-126.f,s)*ss(16.f,1.f,s)*(9.34f+5.6f*warp.y);
        float needle=u-172.16f-.266f*(v+55.f);
        track+=max(0.f,33.8f-abs(needle)*1.42f-abs(v+63.f)*1.07f)*(.834f+.071f*slab);
        track-=ss(-113.f,-37.f,s)*ss(1.41f,-12.f,s)*g((x-23.17f)/5.4f)*4.76f;
        float moraine=g((u+5.37f)/17.4f)*g((v+36.f)/19.31f);
        track-=moraine*(2.03f*terraces+1.30f*broken+1.3f*blocks+1.09f*rift-1.14f);
        track-=g((s+18.1f)/8.33f)*ss(16.f,-9.f,x)*ss(-71.f,-35.f,x)*4.86f;
        track-=g((s+38.63f)/15.41f)*g((x+15.41f)/7.7f)*2.94f;
        float gneiss=1.f-.821f*close;
        float2 layer=outcrops(float2(u,v)+gneiss*float2(3.16f*rift+1.51f*slab,3.37f*warp.y+1.31f*crust));
        float rock=ss(-1.63f*gneiss,3.86f*gneiss,layer.x+.79f*rift);
        float tongue=ss(-3.f*gneiss,2.61f*gneiss,layer.y);
        float flint=mix(rough*1.91f+slab*2.53f+1.21f*crust,slab*.56f+rift*.4f,tongue);
        track+=ss(1.f,-20.f,s)*gneiss*(flint*.51f+rock*(3.4f+.95f*slab+1.48f*rift));
        track+=highGate*g((x-94.11f)/23.81f)*g((s+24.9f)/18.11f)*(21.3f+7.4f*rough+3.3f*slab);
        track+=ss(-119.f,-71.f,s)*ss(7.f,-16.f,s)*g((x-167.4f)/9.76f)*(29.4f+4.7f*rough-2.14f*slab);
        track+=ss(68.f,84.f,x)*ss(212.f,161.f,x)*ss(-124.f,-53.f,s)*ss(12.f,-4.f,s)*(3.14f*slab+5.22f*rift+4.61f*rough);
        float faceRise=ss(-78.f,-43.f,s)*ss(-3.f,-19.f,s);
        track+=faceRise*g((u-23.81f+.168f*(v+33.f))/9.42f)*(6.4f+2.f*rift+1.79f*slab);
        track+=faceRise*g((u+17.41f)/13.71f)*(4.21f+.72f*rough+.64f*crust);
        track-=faceRise*g((x-40.4f)/20.21f)*(4.17f-.96f*slab);
        track+=.53f*rift*g((u-9.f)/38.f)*g((v+16.f)/19.f);
        float dome=ss(-63.f,-32.f,s)*ss(5.f,-13.f,s)*ss(-49.f,-22.f,x)*ss(39.f,14.f,x);
        float ledgeHeight=.71f+.197f*u-.336f*v-4.61f*g((u-22.4f)/11.84f);
        ledgeHeight+=.783f*rough+.241f*slab+2.16f*rock+.59f*rift-.91f*warp.x;
        track=mix(track,ledgeHeight,.416f*dome);
        track=mix(track,summit,pad);
        height=mix(height,track,span);
    }
    if(s> -192.f && x>38.f) {
        // Ice shelves wrap around the east spur. The isolated pyramid stands
        // in front of the saddle. Do not join it to the far plateau.
        float2 plane=float2(x,s)+.91f*warp.xy+.476f*weathering.xy+.33f*rift;
        float a=plane.x,b=plane.y;
        float c=ss(41.f,87.f,x)*ss(185.f,122.f,x)*ss(-135.f,-68.f,s)*ss(40.f,6.f,s);
        float terrace=1.171f*b-3.2f+11.4f*g((b+26.f)/22.f);
        terrace+=8.31f*g((a-96.f+.27f*b)/23.1f)-8.9f*g((a-79.f+.352f*b)/8.7f);
        terrace+=3.7f*g((a-71.f-.17f*b)/8.91f)*g((b+34.1f)/16.f);
        terrace-=.28f*max(0.f,a-108.4f)+1.73f*max(0.f,b+8.f);
        float shelves=fbm(vol,float3(a*.089f,b*.181f,37.214f),5,.612f);
        float cracks=fbm(vol,float3((a+.37f*b)*.134f,b*.039f,13.55f),4,.589f);
        float flank=talus(float2(a*.073f,b*.126f)+.13f*warp.xy,vol);
        float edges=ss(-.087f,.21f,shelves+.33f*cracks+.4f*rift+.31f*flank);
        float front=ss(-14.f,-32.f,b)*ss(-87.f,-63.f,b);
        terrace+=(.68f+.65f*front)*(shelves*4.71f+cracks*3.76f+1.78f*rift+2.13f*flank+1.91f*slab+3.9f*edges-1.81f);
        terrace-=7.13f*ss(.146f,.44f,cracks+.713f*flank)*ss(-36.f,-14.f,b);
        terrace-=4.61f*g((a-109.f)/23.f)*g((b+12.73f)/17.1f);
        terrace+=14.46f*g((a-142.f)/29.f)*g((b+13.1f)/21.f);
        terrace+=.347f*max(0.f,a-111.f)*ss(-66.f,-23.f,b);
        terrace+=g((a-82.f)/15.96f)*g((b+16.4f)/21.f)*(3.4f-.86f*rift+2.38f*flank);
        height=mix(height,terrace,c);
        float toe=ss(106.f,174.f,x+6.1f*rift+5.71f*slab)*ss(-191.f,-114.f,s);
        float low=-84.2f+.591f*(b+48.6f)-.74f*max(0.f,b+24.f);
        low+=9.12f*flank+6.17f*rift+7.31f*cracks+2.71f*shelves+1.41f*slab;
        float pillar=a-185.4f+.241f*(b+34.9f);
        float needle=-14.72f-.832f*max(0.f,-b-35.f)-1.98f*max(0.f,b+35.f);
        needle-=max(-2.55f*pillar,1.38f*pillar)+.036f*abs(pillar);
        needle+=ss(1.f,13.f,abs(pillar)+abs(b+35.f))*(6.11f*flank+4.13f*shelves+2.71f*rift+4.62f*cracks+2.67f*slab);
        float bank=-34.f-.632f*abs(b+24.f)-.734f*abs(a-131.f)+4.41f*shelves+4.67f*cracks+2.71f*flank;
        float ledge=-48.61f-.571f*abs(b+9.f)-.74f*abs(a-221.1f)+1.71f*slab+3.14f*rift+2.17f*cracks;
        height=mix(height,max(max(low,ledge),max(needle,bank)),toe);
    }
    if(s> -39.f && abs(x)<91.f){
        // The raised instrument pad is surrounded by a wind-carved apron.
        // Break the near silhouette with shattered rock and a low cornice.
        float mask=ss(-39.f,-21.f,s)*ss(72.f,42.f,abs(x));
        float runoff=x-.27f*s+.77f*rift+1.19f*warp.z;
        float cut=ss(.013f,.31f,rough+.361f*rift+.18f*slab);
        float gap=ss(-5.f,-19.f,runoff);
        float back=ss(-9.f,15.f,s);
        float path=ss(-22.f,-9.f,s)*ss(11.f,4.f,s);
        float bed=-.667f*s-.14f*max(0.f,-s-10.f)-.006f*sq(min(0.f,s+13.f));
        bed-=.191f*max(0.f,abs(x-4.1f)-7.f);
        bed-=(4.8f+.22f*abs(runoff))*gap;
        bed-=4.71f*g((runoff-26.21f)/6.f);
        bed-=1.51f*max(0.f,s-4.14f)+.036f*sq(max(0.f,s-6.f));
        bed+=3.21f*g((runoff-15.4f)/4.39f)*g((s+.36f)/9.21f);
        bed+=3.83f*g((runoff-42.6f)/9.11f)*g((s+5.f)/8.36f);
        bed+=2.94f*g((runoff+12.9f)/6.43f)*g((s+5.f)/11.76f);
        float rock=ss(5.87f,11.46f,abs(runoff-3.86f));
        float shake=fbm(vol,float3(xy*.437f,54.6f),5,.621f);
        bed+=(.057f+.93f*rock+1.16f*back+.167f*(1.f-path))*(.89f*rough+.89f*slab+.43f*crust+.841f*shake+.313f*cut);
        bed=mix(bed,summit-.019f,pad);
        height=mix(height,bed,mask);
    }
    if(s> -63.f && s< -4.f && abs(x-3.f)<23.f){
        // Sight line to the foot of the station. Keep the top of the cornice
        // under the deck, including the edge closest to the camera.
        float envelope=2.76f-.215f*s+.43f*rough+.26f*slab+.49f*rift;
        float low=ss(-63.f,-36.f,s)*ss(-4.f,-9.f,s)*ss(23.f,9.f,abs(x-3.f));
        height=mix(height,min(height,envelope),low);
    }
    if(s> -47.f && s<27.f && abs(x)<59.f){
        float pocket=x+.71f*rough+1.11f*rift+.47f*slab;
        float slope=s+.49f*rough+.71f*crust;
        float patch=ss(-43.f,-26.f,s)*ss(-7.f,-14.f,s);
        float chine=g((pocket-6.71f+.11f*(s+21.f))/2.71f)*g((slope+23.f)/5.17f);
        float shelf=g((slope+17.81f-.27f*(pocket+11.f))/2.17f)*g((pocket+10.41f)/4.71f);
        float raised=g((pocket-15.f)/6.61f)*g((slope+2.41f)/2.31f);
        float spur=g((pocket+15.f)/3.72f)*g((slope+.64f)/5.51f);
        float arm=g((pocket-37.83f)/11.31f)*g((slope-7.64f+.47f*(pocket-37.f))/9.1f)*ss(20.f,11.f,s);
        float roll=ss(.012f,.38f,rift+.236f*slab);
        float grit=fbm(vol,float3(xy*1.64f,57.13f),4,.613f);
        height+=patch*ss(34.f,17.f,abs(x))*(.16f*rough+.19f*slab+.13f*crust+.093f*grit-.12f);
        height+=ss(56.f,43.f,abs(x))*((.89f*chine+1.17f*shelf+1.51f*raised+2.13f*spur)*(1.f+.51f*roll+.38f*grit+.31f*slab)
                 +arm*(11.9f+4.2f*rift+2.71f*slab+3.71f*rough));
    }
    float roadPlane=(-613.11f+.2537f*x-sa*s)/ca;
    height=mix(height,roadPlane,ss(14.f,4.99f,abs(crossRoad))*ss(-99.f,-61.f,x)*ss(177.f,131.f,x));
    if(s> -1061.f && s< -730.f){
        // Cross section above the convoy. The left shoulder descends to the
        // road. Three independently surveyed shelves catch the cross light.
        float shelf=ss(-1061.f,-1034.f,s)*ss(-951.f,-980.f,s)*ss(-114.f,-58.f,x)*ss(112.f,69.f,x);
        float oldBed=-78.71f+clamp(x*.249f,-13.f,12.f)-.459f*(s+1023.f);
        float longitudinal=s+1021.f-.321f*(x-37.f)+1.6f*rough+1.f*rift;
        float nose=s+990.f-.238f*(x-25.f)+1.83f*rough+.65f*crust;
        float shelf1=g(longitudinal/9.48f)*g((x-41.f)/19.f);
        float shelf2=g((nose-5.1f)/12.15f)*g((x-35.f)/21.f);
        float shelf3=g((s+1028.7f-.06f*(x-29.f))/3.61f)*g((x-29.1f)/5.7f);
        float passRib=g((s+1018.23f-.441f*(x+32.f)-1.81f*rough)/6.19f)*g((x+29.f)/23.1f);
        oldBed+=7.4f*shelf1+16.71f*shelf2+4.53f*shelf3+4.51f*passRib;
        oldBed+=1.013f*rough+.864f*rift+.912f*slab+.47f*crust;
        float faultX=x+2.26f*rift+1.01f*crust+1.76f*rough;
        float faultY=s+1.7f*rough+.891f*slab+1.18f*rift;
        float passHang=7.8f-.47f*abs(faultX-29.f-.32f*(faultY+983.f))-1.01f*abs(faultY+982.11f-.182f*(faultX-26.f));
        float outflank=7.81f-.41f*abs(faultX-43.f+.3f*(faultY+1018.f))-.713f*abs(faultY+1016.79f-.376f*(faultX-38.f));
        float crag1=-71.69f+.096f*(x-25.f)-.209f*(s+981.9f)+.75f*slab+1.41f*rift;
        float coupling=ss(-10.f,5.f,passHang)*.82f;
        crag1-=2.38f*ss(.26f,.01f,seam((faultX+.41f*faultY)/6.73f));
        oldBed=mix(oldBed,max(oldBed,crag1+min(0.f,passHang)),coupling);
        float crag2=-61.61f+.04f*(x-41.f)-.462f*(s+1015.4f)+1.85f*rift+1.41f*slab;
        oldBed=mix(oldBed,max(oldBed,crag2+min(0.f,outflank)),ss(-5.9f,4.8f,outflank)*.69f);
        float spike=-59.96f-1.426f*abs(faultX+12.7f+.46f*(faultY+1037.f))-1.44f*abs(faultY+1037.9f);
        oldBed=max(oldBed,spike+1.46f*slab);
        float fracture=ss(-.264f,.237f,rift+rough)*(.32f+.59f*ss(-.24f,.081f,slab));
        oldBed+=fracture*(2.36f*rough+1.76f*slab+1.62f*crust);
        height=mix(height,oldBed,.965f*shelf);
        float layby=ss(-1027.f,-992.f,s)*ss(-947.f,-959.f,s)*g((x+44.f)/26.3f);
        height=mix(height,roadPlane+.349f*rough+.27f*crust,layby);
        float remnant=g((x+44.f)/5.91f)*g((s+974.83f-.251f*(x+44.f))/2.33f);
        height+=remnant*(2.97f+.631f*crust);
        height+=g((s+982.3f-.22f*(x+51.f))/4.72f)*g((x+54.f)/11.61f)*(2.8f+1.64f*rough+.92f*slab);
        height+=g((s+951.f-.096f*(x-36.f))/6.19f)*g((x-44.1f)/13.92f)*(4.87f+1.78f*rough+1.1f*slab);
        float knoll=ss(-962.f,-929.f,s)*ss(-731.f,-804.f,s)*ss(-28.f,-67.f,x)*ss(-282.f,-188.f,x);
        float plinth=-139.2f-.29f*(s+845.f)+.026f*x;
        float brow=x+114.f-.36f*(s+864.f)+2.83f*rough;
        plinth+=max(-3.f,18.61f-.263f*abs(brow)-.461f*abs(s+849.7f-.21f*x));
        plinth+=max(0.f,6.81f-.51f*abs(brow-18.f)-.261f*abs(s+879.f))+2.61f*rough+1.41f*rift+.86f*crust+1.53f*slab;
        height=mix(height,plinth,.864f*knoll);
    }
    if(s> -944.f&&s< -783.f){
        float slip=x+109.7f-.467f*(s+851.31f)+3.31f*rough+1.36f*crust;
        float bulb=ss(-918.f,-873.f,s)*ss(-798.f,-831.f,s)*ss(66.f,28.f,slip)*ss(-71.f,-39.f,slip);
        float h=-127.98f-.17f*(s+855.f)+1.91f*rough+1.76f*slab+1.36f*crust;
        h+=max(-9.f,7.4f-.231f*abs(slip+1.51f)-.241f*abs(s+850.14f));
        h-=7.61f*g((slip-22.11f)/8.61f);
        h+=3.07f*g((slip-7.97f)/4.61f)-2.43f*g((slip-.13f)/2.14f);
        height=mix(height,h,bulb*.891f);
    }
    control*=1.f-.97f*max(road,south);
    float footing=benchZone(xy);
    if(footing>0.f){
        float2 shelf=carveBench(xy,vol);
        height=mix(height,shelf.x,footing);
        control=mix(control,shelf.y,footing);
    }
    if(s> -885.f&&s< -290.f&&abs(x)<302.f){
        float weight=ss(-885.f,-808.f,s)*ss(-290.f,-360.f,s)*ss(302.f,242.f,abs(x));
        float relief=seracRelief(xy,rough,rift,crust,slab,vol);
        height=mix(height,relief,weight);
    }
    if(s> -439.f && s< -13.f && abs(x)<294.f){
        float edge=ss(-439.f,-382.f,s)*ss(294.f,223.f,abs(x));
        float near=ss(-123.f,-48.f,s);
        float fill=ss(-13.f,-41.f,s);
        float weight=edge*fill*(1.f-.97f*ss(-113.f,-68.f,s));
        weight*=1.f-.59f*ss(122.f,174.f,x)*ss(-154.f,-71.f,s);
        float3 fold=turbulence(vol,float3(xy*.064f,23.f));
        float2 pt=xy+(2.031f*fold.xz+1.77f*float2(slab,crust)+.443f*rough)*(1.f-.693f*near);
        float face=summitHeight(pt);
        face+=(rough*1.893f+rift*1.86f+slab*.76f+1.81f*crust+1.62f*fold.y)*(1.f-.66f*near);
        face+=ss(-441.f,-390.f,s)*ss(-109.f,-183.f,s)*rockLedges(xy,vol);
        height=mix(height,face,weight);
    }
    if(s> -165.f && s< -9.f && x> -117.f && x<223.f){
        float span=ss(-165.f,-121.f,s)*ss(-117.f,-69.f,x)*ss(223.f,181.f,x);
        float ridgeEast=ss(18.f,53.f,x);
        float padSafe=ss(-9.f,-29.f,s+5.f*ss(23.f,0.f,abs(x)));
        float peak=ss(136.f,172.f,x)*ss(-124.f,-62.f,s);
        float weight=span*padSafe*(1.f-peak);
        float fine=ss(-81.f,-31.f,s)*ss(113.f,36.f,x);
        float3 wind=turbulence(vol,float3(xy*.097f,73.f));
        float3 grain=turbulence(vol,float3(xy*.307f,33.f));
        float amplitude=(1.f-.696f*fine)*(.77f+.37f*ridgeEast);
        float2 uv=xy+amplitude*(1.43f*wind.xy+.891f*grain.yz+.607f*float2(rough,slab));
        float a=uv.x,b=uv.y;
        float core=crownHeight(uv);
        float fin=0;
#define LEDGE(x1,y1,x2,y2,r,dh) fin+=(dh)*fluting(uv,float2(x1,y1),float2(x2,y2),r)
        LEDGE(-38,-115,-17,-93,5.7,3.7);
        LEDGE(-53,-133,-36,-109,12,5.8);
        LEDGE(-51,-126,-38,-109,4,-4.2);
        LEDGE(-38,-118,-35,-107,4,3.91);
        LEDGE(-28,-115,-24,-93,6,-5);
        LEDGE(-19,-105,-13,-71,4,3.5);
        LEDGE(-22,-84,-17,-75,3,3);
        LEDGE(-18,-75,-8,-74,3.4,2.9);
        LEDGE(-31,-101,-22,-82,4,-4);
        LEDGE(-26,-96,-23,-61,6,-5);
        LEDGE(-8,-96,-4,-64,5,-3);
        LEDGE(-6,-85,3,-70,6,5.3);
        LEDGE(-4,-78,2,-49,4,-2.3);
        LEDGE(2,-118,16,-65,4,-3.9);
        LEDGE(11,-104,4,-75,4,4.3);
        LEDGE(9,-77,1,-54,6,-3);
        LEDGE(17,-86,10,-51,5,4);
        LEDGE(24,-92,20,-55,4.6,-6);
        LEDGE(32,-74,24,-52,5,-4);
        LEDGE(31,-68,41,-49,12,5.8);
        LEDGE(38,-69,39,-38,6,-6.3);
        LEDGE(41,-53,58,-54,11,7.2);
        LEDGE(38,-65,55,-65,6,-7.1);
        LEDGE(49,-56,56,-48,4.7,6.2);
        LEDGE(61,-53,66,-27,5.6,-5.7);
        LEDGE(68,-49,53,-33,6,5.7);
        LEDGE(63,-44,61,-31,6,-4.3);
        LEDGE(73,-40,72,-18,5,5.31);
        LEDGE(79,-46,81,-25,4,-6.8);
        LEDGE(82,-53,85,-14,5,5.4);
        LEDGE(94,-61,108,-35,6,7.3);
        LEDGE(100,-61,115,-37,6,-7.6);
        LEDGE(106,-58,118,-42,4,5.1);
        LEDGE(115,-86,82,-66,8,-4.4);
        LEDGE(61,-74,76,-56,8,-5.5);
        LEDGE(44,-92,65,-78,6,6.34);
        LEDGE(33,-108,51,-87,5,-5.4);
        LEDGE(36,-131,14,-104,4.6,6.3);
        LEDGE(23,-126,26,-99,4.7,-6.1);
        LEDGE(16,-121,31,-95,7,4.1);
        LEDGE(15,-141,70,-82,8.3,-6.1);
        LEDGE(117,-91,155,-81,10,6.1);
        LEDGE(110,-98,143,-84,13,-5.3);
        LEDGE(111,-133,153,-102,11,8);
        LEDGE(51,-125,127,-91,11,-6);
#undef LEDGE
        float slices=fbm(vol,float3(.094f*a,.519f*(b+.113f*a),61.1f),4,.56f);
        float wash=fbm(vol,float3(.397f*(a-.11f*b),.091f*b,72.3f),5,.55f);
        float dark=ss(.138f,.377f,.412f*rough+.681f*slices+.36f*slab+.24f*wind.z);
        core+=amplitude*(1.78f*rift+1.36f*rough+1.38f*slab+.81f*crust+1.81f*slices+.971f*wash+1.57f*dark);
        core+=fin*(1.f-.583f*fine);
        if(s> -82.f && s< -11.f && x> -36.f && x<72.f){
            float2 lips=corniceLip(xy+.51f*wind.xy+.29f*grain.yz);
            float edge=ss(-82.f,-62.f,s)*ss(-11.f,-25.f,s)*ss(-36.f,-20.f,x)*ss(72.f,53.f,x);
            float over=ss(-1.36f,.73f,lips.x);
            float crusted=ss(-.31f,.58f,lips.y);
            float jut=.88f*g((x+1.6f)/1.47f)*g((s+49.27f)/4.36f);
            jut+=.91f*g((x+11.3f)/2.3f)*g((s+56.3f)/3.15f);
            jut+=.49f*g((x-3.1f)/2.48f)*g((s+31.7f)/2.91f);
            core+=edge*(jut+1.f*over+.49f*crusted+.34f*slab+.46f*wash-.21f+.49f*grain.z);
        }
        height=mix(height,core,weight);
    }
    if(s> -34.f && s<16.f && x> -53.f && x<61.f){
        float a=x+.37f*slab+.64f*rough,b=s+.48f*rift;
        float banks=ss(-34.f,-22.f,s)*ss(16.f,8.f,s)*ss(-53.f,-36.f,x)*ss(61.f,39.f,x);
        float clear=ss(7.68f,11.21f,length(float2(x-3.91f,.89f*s)));
        float lump=g((a-13.7f+.21f*b)/1.35f)*g((b+2.83f)/1.59f);
        lump+=.63f*g((a-16.7f-.44f*b)/2.1f)*g((b+6.56f)/2.43f);
        lump+=.81f*g((a+9.9f+.26f*b)/2.36f)*g((b+.56f)/2.15f);
        float eroded=ss(.23f,.68f,.611f*rift+.39f*rough+.47f*slab+.54f*crust);
        float furrow=.63f*g((a+6.87f-.51f*(b+14.f))/2.31f)*g((b+11.87f)/6.36f);
        furrow+=.81f*g((a-18.6f+.43f*(b+14.f))/3.4f)*g((b+9.4f)/8.7f);
        height+=banks*clear*(1.52f*lump-.61f*furrow+.477f*crust+.42f*slab+.69f*rift+.44f*eroded-.33f);
    }
    if(s< -1088.f&&x< -11.f){
        float up=g((x+21.33f)/6.33f)*g((s+1114.8f-.29f*(x+24.4f))/4.86f);
        float flat=ss(-13.1f,-22.34f,x)*ss(-1122.f,-1114.f,s)*ss(-1088.f,-1098.79f,s);
        height=mix(height,(-647.71f-sa*s)/ca+.193f*rough,flat);
        height+=2.681f*up;
    }
    return float2(height,control);
}
kernel void sculpt(Target dest [[texture(0)]],Volume vol [[texture(1)]],uint2 id [[thread_position_in_grid]]){
    float2 uv=(float2(id)+.5f)/float2(dest.get_width(),dest.get_height());
    float2 r=ridgeField(stripXY(uv),vol);
    dest.write(float4((r.x+360.f)/512.f,r.y,0,1),id);
}
inline float2 profileSample(Image terrain,float2 p){
    return terrain.sample(linearClamp,stripUV(p)).rg*float2(512.f,1.f)-float2(360.f,0);
}
inline bool traceSlope(ViewRay r,Image terrain,float limit,thread float& hit){
    float3 ro=slopeSpace(r.o-crestOrigin),rd=slopeSpace(r.d);
    float end=min(limit,(62.f-ro.y)/max(.001f,rd.y));
    float d=.1f,last=0;
    for(int i=0;i<245;i++){
        if(d>end)return false;
        float3 p=ro+rd*d;
        float h=profileSample(terrain,p.xy).x;
        float diff=p.z-h;
        if(diff<=.006f){
            for(int j=0;j<8;j++){
                float m=.5f*(last+d);
                float3 q=ro+rd*m;
                if(q.z>profileSample(terrain,q.xy).x)last=m;else d=m;
            }
            hit=d;
            return true;
        }
        last=d;
        d+=max(.142f,diff*.307f);
    }
    return false;
}
