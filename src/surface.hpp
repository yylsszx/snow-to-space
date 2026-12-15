#include "approach.hpp"
#include "haul.hpp"
#include "excavation.hpp"
#include "bore_path.hpp"
#include "flight_path.hpp"
#include "climb.hpp"
void ground(Frame &f, float t){
    // Site datum is the top of the cylindrical liner. One radius = 1000 units.
    // Along-track distance, elevation, pitch (degrees), focal length (in 960px).
    V4 path=sample(t,{
        {17,{1994,-51,-10,640}}, {17.5,{1959,-23.5,-9.6,640}}, {18,{1933,-1.32,-9.3,640}},
        {18.5,{1911.9,14.16,-8.6,640}}, {19,{1898.3,25.53,-8,640}},
        {19.5,{1882,37.54,-7.4,640}}, {20,{1866.1,48.37,-6.9,640}},
        {20.5,{1851.9,58,-6.1,640}}, {21,{1839.14,66.52,-4.72,640}},
        {21.5,{1826.2,74.69,-2.06,640}}, {22,{1814.8,80.9,1.29,640}},
        {22.4,{1804.1,85.44,3.66,640}}, {22.8,{1793.05,89.21,5.92,640}},
        {23,{1787.41,90.8,6.98,640}}, {24,{1753.4,103.5,11.26,640}},
        {25,{1705.3,114.9,14.88,640}}, {26,{1645.6,125.1,17.64,640}},
        {27,{1579,135,19.92,640}}, {28,{1507.5,144.2,21.89,640}},
        {29,{1420,152.2,23.79,640}}, {30,{1299,159.4,28.35,602}},
        {31,{1254,171.2,33.32,556}}, {32,{1246,190,35.46,584}},
        {33,{1227,210,36.84,623}}, {34,{1193,231.6,38.66,640}},
        {35,{1084,261,43.52,640}}, {36,{1010,276,48.8,640}}, {37,{904,301,55.1,640}},
        {38,{799,334,61.2,640}}, {39,{697,370,66.55,640}}, {40,{600,408,71.22,640}},
        {41,{507,453,75.05,640}}, {42,{416,503,78.4,640}}, {43,{338,563,81.25,640}},
        {44,{268,640,83.56,640}}, {45,{210,762,85,640}}, {46,{142,976,86,640}},
        {47,{67,1321,86.47,640}},
        // Measured lip axes and the centre of the lower cloud constrain both
        // the tilt and the retreat. Keep the same focal length during the turn.
        {47.5,{83,1502,85.97,640}}, {48,{168,1681,84.21,640}},
        {48.5,{302.3,1921,81.81,640}}, {49,{474,2291,79.46,640}},
        {49.5,{684.6,2783.5,77.4,640}}, {50,{1009,3609,75.91,640}},
        {50.5,{1468,4738,74.48,640}}, {51,{2125.9,6225,73.02,640}},
        {51.5,{3112,8105,71.17,640}}, {52,{4489,10147,69.2,640}},
        {52.5,{6438,12431,67.1,640}}, {53,{9507,15264,64.98,640}},
        {53.5,{14890,18210,64.14,640}}, {54,{23809,21981,65.14,640}},
        {54.6,{39840,27150,69.81,640}}
    });
    V4 early=approach(t);
    if(t<17.5f)path={-early.y,early.z,early.w,640.f};
    float flypast=smooth(22.f,22.46f,t)*(1.f-smooth(22.68f,23.03f,t));
    path.x+=.617f*flypast;
    path.y-=.093f*flypast;
    // The rim and tower caps constrain pitch. The tangent cone on the dome
    // gives the remaining three components close to the flyover (flyover_fit.py).
    V4 fly=sample(t,{{20,{0,0,0,0}},{20.61,{0,0,0,0}},
        {21,{.086,.34,-.237,-.31}},{21.44,{.153,.044,-.502,-.429}},
        {21.67,{.179,-.04,-.481,-.49}},{22,{.172,.31,-.376,-.71}},
        {22.23,{.101,.385,-.487,-.826}},{22.37,{.057,.362,-.557,-.874}},
        {22.5,{.021,.213,-.567,-.91}},{22.75,{-.032,-.265,-.553,-.941}},
        {23,{-.074,-.94,-.351,-.94}},{23.125,{-.168,-1.46,-.378,-.924}},
        {23.25,{-.267,-1.91,-.651,-.887}},{23.5,{-.33,-2.17,-.93,-.799}},
        {24,{-.083,-1.551,-.59,-.52}},{24.5,{0,-.42,-.11,-.24}},
        {25.3,{0,0,0,0}},{26,{0,0,0,0}}});
    path.x-=fly.y;
    path.y+=fly.z;
    path.z+=fly.w;
    // The summit has a local origin so moving the site datum does not change
    // the established lens path through the nearby ice and snow.
    f.model[4]=V4{0.f,5.06f,23.67f,0.f}*smooth(16.1f,18.9f,t);
    float quarryView=smooth(23.3333f,23.57f,t)*smooth(34.69f,33.91f,t);
    if(t<23.57f){
        path.x-=f.model[4].y;
        path.y+=f.model[4].z;
    }
    if(quarryView>0.f)path+=(excavationView(t)-path)*quarryView;
    // The rig passing the station is in local metres. Preserve its measured
    // lens and camera while the deep excavation is drawn in shaft-radius units.
    const V4 local=path;
    f.model[5]={sinf(rad(path.z)),cosf(rad(path.z)),path.w,0};
    float blend=boreAmount(t);
    if(blend>0.f)path+=(boreView(t)-path)*blend;
    float climb=smooth(46.29f,47.96f,t);
    V4 turn=climb>0.f?climbAttitude(t):V4{};
    if(climb>0.f)path+=(climbLens(t)-path)*climb;
    float a=rad(path.z);
    float lateral=sample(t,{{50,{0,0,0,0}},{51,{.0042,0,0,0}},{52,{.0141,0,0,0}},{52.5,{.0281,0,0,0}},{53,{.0578,0,0,0}},{54,{.217,0,0,0}},{54.6,{.36,0,0,0}}}).x;
    lateral=lerp(lateral,turn.y,climb);
    V3 look=simd_normalize(V3{lateral,cosf(a),-sinf(a)});
    V3 up={0,sinf(a),cosf(a)};
    V3 right=simd_normalize(simd_cross(look,up));
    float roll=rad(turn.z*climb);
    right=right*cosf(roll)+up*sinf(roll);
    up=simd_cross(right,look);
    f.look={look.x,look.y,look.z,0};
    f.right={right.x,right.y,right.z,0};
    f.up={up.x,up.y,up.z,0};
    f.eye={0,-path.x,path.y,path.w};
    f.eye.x=sample(t,{{17,{4.95,0,0,0}},{17.5,{4.26,0,0,0}},{18.5,{2.95,0,0,0}},{19,{1.98,0,0,0}},{20,{.72,0,0,0}},{21,{.4,0,0,0}},{22,{.04,0,0,0}},{23,{-.13,0,0,0}},{24,{0,0,0,0}}}).x;
    if(t<17.5f)f.eye.x=early.x;
    f.eye.x+=.126f*flypast+fly.x;
    if(t<34.25f)f.eye.x=lerp(f.eye.x,excursion(t),quarryView);
    if(blend>0.f){
        float x=f.eye.x;
        f.eye.x=lerp(f.eye.x,boreShift(t).x,blend);
        f.model[4]+=V4{f.eye.x-x,local.x-path.x,path.y-local.y,0};
    }
    f.eye.x=lerp(f.eye.x,turn.x,climb);
    f.land={32,-1380,877,86};
    if(t>=15.f && t<23.72f){
        float u=smooth(22.77f,23.72f,t);
        f.land=V4{4,-1771,236,72}*(1-u)+f.land*u;
    }
    if(t<15.f)f.land={8,-2704,173,-577};
    f.well={3.94f,-1771.88f,82.7f,6.61f};
    if(t<12.f)f.well={-32.69f,-2678.f,-562.13f,10.34f};
    float column=(t-8.f)*3.8232f;
    f.model[28]={column,column*.143f,column*.2537f,0};
    // Swing the boom about its circular bearing, leaving the conveyor planted.
    auto swing=[&](float x,float y,float yaw){
        return V4{x-x*cosf(yaw)+y*sinf(yaw),y-x*sinf(yaw)-y*cosf(yaw),0,yaw};
    };
    V4 gantry=sample(t,{{21,{-16.4,-12.8,0,0}},{22.5,{-12.44,-12.8,0,0}},
        {23,{-10.19,-12.8,0,0}},{23.5,{-7.78,-11.5,0,0}},
        {24,{-5.33,-10.96,0,0}},{24.5,{-2.68,-10.4,0,0}},{25,{0,-9.74,0,0}},
        {25.5,{2.45,-8.93,0,0}},{26,{5.03,-7.88,0,0}},{26.5,{7.55,-6.6,0,0}},
        {27,{9.41,-5.12,0,0}},{27.5,{9.7,-3.51,0,0}},
        {28,{9.7,-1.81,0,0}},{28.5,{9.7,0,0,0}},{29,{9.7,2.03,0,0}},
        {29.5,{9.7,4.4,0,0}},{30,{9.7,6.99,0,0}},{30.5,{9.7,9.65,0,0}}});
    f.model[29]=swing(20.2835f,-1577.775f,rad(gantry.x));
    f.model[30]=swing(63.3866f,-1427.297f,rad(gantry.y));
    // Cargo aircraft cross above the crest and recede into the yard.
    auto airlift=[&](V4 meas){
        float d=meas.z*(t<26.f?f.eye.w/640.f:1.f);
        V3 w=f.eye.xyz+look*d+right*((meas.x-480)*d/f.eye.w)+up*((252-meas.y)*d/f.eye.w);
        return V4{w.x,w.y,w.z,meas.w};
    };
    f.model[24]=airlift(sample(t,{{18,{1150,-500,21,-.61}},{21,{897,-62,41,-.43}},
        {21.5,{846,23,52,-.32}},{22,{814,65,65,-.21}},{22.4,{779,83,76,-.145}},
        {23,{736,71,89,-.1}},{23.5,{710,54,101,-.06}},{25,{642,6,149,0}},{27,{614,-83,221,.2}}}));
    f.model[25]=airlift(sample(t,{{17,{703,-281,88,.2}},{20.5,{625,31,153,.11}},
        {21.5,{614,82,181,.07}},{22,{607,82,198,.02}},{23,{581,55,219,0}},{25,{552,0,306,-.04}},{27,{519,-87,410,-.2}}}));
    f.model[26]=airlift(sample(t,{{17,{294,-109,215,0}},{19.5,{277,29,266,.22}},
        {20.5,{265,115,278,.18}},{21,{263,141,284,.13}},{21.5,{266,143,292,.09}},
        {22,{267,130,306,.03}},{23,{277,80,321,.01}},{24,{284,31,339,.0}},{27,{332,-97,401,-.13}}}));
    f.model[27]={-418.4f+8.f*(t-22),-793.f+38.f*(t-22),211.3f+2.2f*(t-22),0};
    // Thirteen trajectories over the well in world coordinates.
    if(t>=22.f&&t<52.f)cargoFlights(f,t);
    for(int lane=0;lane<8;lane++){
        float when[]={27.25f,27.25f,29.5f,29.5f,31.5f,31.5f,31.5f,31.5f};
        float v[][2]={{-3.05f,1.68f},{-3.42f,2.17f},{-2.26f,1.41f},{-2.56f,1.41f},
                      {-1.72f,1.85f},{-2.79f,1.74f},{-2.1f,1.7f},{-2.11f,1.45f}};
        for(int way=0;way<2;way++){
            float dx=(t-when[lane])*v[lane][way];
            f.model[8+lane+8*way]=lane>=6?V4{0,0,0,dx/roads[lane].r}:V4{dx,dx*roads[lane].incline,dx*roads[lane].grade,0};
        }
    }
    // Two lead vehicles enter the switchback from the south-west.
    for(int j=0;j<2;j++){
        float x=(j?-42.71f:-24.13f)+(t-31.5f)*(j?1.42f:1.71f);
        float theta=atanf(roads[4].incline+bendGrade(x));
        float y=roadY(roads[4],x)+bendLane(x)-2.01f;
        float z=roadZ(roads[4],x)+.51f*smooth(-11.f,-52.f,x)+.046f;
        f.model[6+j]={x,y,z,theta+PI_F};
    }
    f.weather=sample(t,{
        {21,{.79,.63,.14,.35}},{23,{.52,.57,.12,.25}},{25,{.46,.52,.1,.23}},
        {28,{.39,.5,.14,.22}},{30,{.29,.44,.18,.24}},{32,{.095,.36,.19,.21}},
        {34,{.013,.31,.17,.22}},{38,{.004,.26,.17,.23}},{42,{.006,.26,.185,.24}},
        {46,{.006,.27,.21,.26}},{49,{.012,.35,.22,.26}},{51,{.048,.51,.24,.28}}
    });
}
