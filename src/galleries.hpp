// Buildings are placed in cylindrical coordinates. A radius of 1000 is the
// finished rim at sea level. Positive depth goes down, local -Y points inward.
namespace pit {
constexpr Color graphite=0x2e383e, steel=0x565f63,bright=0x899094,
    stone=0x6a7072,rail=0xc59966;
void place(Builder &m,float a,float r,float h){
    float b=rad(a);
    m.basis({r*sinf(b),r*cosf(b),-h},-b);
}
void guides(Builder& m){
    struct Track{float angle,radius,h0,h1,w;};
    const Track guide[]={
        {-143.6,951,264,1376,1.1}, {-110.68,946,215,1112,1.02},
        {-78.08,938.78,423,1086,1.18},{-75.00,994.81,61,633,1.07},
        {-39.24,978.33,57,724,.98},{-19.62,979.62,60,719,1},
        {.67,980.32,61,907,.91},{30.24,978.97,72,864,.87},
        {63.49,972.96,62,904,1.09},{-32.76,958.2,961,1573,1.21},
        {-7.46,948.64,908,1710,1.05},{15.19,944.19,683,1506,1.03},
        {76.57,916.04,872,1453,1.12},{85.6,906.07,406,1603,1.19},
        {97.89,907.38,1123,1877,1.24},{117.31,974.5,118,887,1.08},
        {133.9,928,619,1492,1.23},{153.2,978,81,1072,1.1},
        {171.24,962,703,1459,.98},{-163.2,964,255,1273,1.02}};
    for(auto q:guide){
        place(m,q.angle,q.radius,q.h0);
        float h=q.h1-q.h0,w=q.w;
        m.box({0,6,-h*.5f},{11.7f*w,8,h+6},graphite,Wall);
        m.box({0,1.5f,-h*.5f},{5.1f*w,3.3f,h},0x171e23,Wall);
        for(float s:{-1.f,1.f}){
            m.box({s*3.66f*w,.2f,-h*.5f},{2.97f*w,3.9f,h},rail,Brass);
            m.box({s*4.47f*w,-1.81f,-h*.5f},{.71f*w,.64f,h},0xeace99,Brass);
            m.box({s*6.1f*w,2,-h*.5f},{.87,5.2f,h},graphite,Wall);
        }
        for(float z=19;z<h-9;z+=36.5f){
            float d=max(4.f,994.f-q.radius);
            m.box({0,d*.54f,-z},{16.f*w,d,2.8f},steel,Wall);
            if(m.rnd()<.34f){
                for(float s:{-1.f,1.f})m.box({s*6.3f*w,-.5f,-z},{3.1,4.4,4.8},0xab9e86,Brass);
                m.box({4.7f,-3.4f,-z},{.94,1.1,1.5},0x82897b,Beacon);
            }
        }
        m.box({0,1.3f,-h},{13*w,13,7.5},steel,Wall);
        for(float x:{-4.f,4.f}){
            m.box({x*w,-4.8f,-h+1},{2.2,4.6,2.9},0x9b9a85,Beacon);
            m.box({x*w,.5f,-h-4},{2.9,7,4.8},rail,Brass);
        }
    }
}
// Lift platforms with open guard rails and equipment hanging under the deck.
void platform(Builder& m,float az,float r,float h,float width,float depth,int lamps,bool tower=false){
    place(m,az,r,h);
    m.box({0,depth*.48f,-3.61f},{width,depth,6.3f},0x343b40,Wall);
    m.box({0,depth*.48f,.38f},{width+2.f,depth+.8f,1.71f},0x788285,Wall);
    m.box({0,-1.2f,6.31f},{width+2,1.08f,.64f},0xb6bfb8,Wall);
    m.box({0,-1.f,3.49f},{width,1.04f,.71f},steel,Wall);
    m.box({0,-.8f,-8.07f},{width+1,.72f,2.45f},0x252d2f,Wall);
    int n=int(width/9.f);
    for(int j=0;j<=n;j++){
        float x=width*(float(j)/n-.5f);
        m.box({x,-.88f,2.9f},{.9f,1.16f,6.61f},bright,Wall);
        if(j%3==0){
            m.box({x,-.3f,-5.8f},{2.2f,3.15f,8.43f},steel,Wall);
            m.beam({x,2,-6},{x,depth,-34},2.4f,graphite,Wall);
        }
        if(j==n)break;
        float y=m.rand(.21f,.85f)*depth,span=m.rand(2.f,8.f);
        m.box({x+4,y,1+.5f*span},{m.rand(3,10),m.rand(4.f,10.f),span},m.pick({steel,graphite,bright,stone}),Wall);
        if(m.rnd()<.43f)m.box({x+4,y,1+span},{m.rand(2,4),6,1.1f},bright,Wall);
    }
    for(int j=0;j<lamps;j++){
        float x=m.rand(-.46,.46)*width,y=m.rand(-1,depth*.81f);
        float z=m.rand(1.f,6.2f);
        m.box({x,y,z},{m.rand(1.34,4.16),2.47,2.4},m.pick({0xd1e1e3,0x919580,0xbab7a4,0x95a8b5}),Beacon);
        if(m.rnd()<.21f)m.box({x,-1.74f,-5.3f},{5.6,1.11,1.52},0x738181,Beacon);
    }
    if(!tower)return;
    float x=width*.345f;
    m.box({x,5.7f,9},{20,13,18},steel,Wall);
    m.box({x,2,18.3f},{15,7,3},bright,Wall);
    m.box({x,-2,8},{14,2,6},0xf8e9cc,Beacon);
    m.box({x+3.f,2,27},{1.12f,1.9f,33},0xb4ab9b,Wall);
    m.beam({x-5,1,36},{x+22,1,20},2.4f,bright,Wall);
    m.beam({x+3,1,42},{x+21,1,20},.54f,steel,Wall);
    for(float s:{-1.f,1.f})m.box({x+s*5,-.17f,14.f},{2.6,2.5,6.1},0xcdad82,Beacon);
}
void catwalks(Builder& m){
    // Five surveyed maintenance cradles across the northern face.
    platform(m,-54.1,965,513,207,28,22,true);
    platform(m,-13.45,961,334,189,37,17,true);
    platform(m,14.05,965,198,158,31,24,false);
    platform(m,52.44,955,533,221,44,11,false);
    platform(m,63.3,967,331,76,28,4,false);
    platform(m,-78.14,922,1067,178,39,29,false);
    platform(m,-110.68,935,642,143,26,11,false);
    platform(m,-32.05,931,981,93,51,4,false);
    platform(m,-31.4,931,1532,68,49,5,false);
    platform(m,76.44,898,1089,65,47,1,false);
    platform(m,83.7,896,966,108,51,2,false);
    platform(m,85.53,892,1378,103,37,2,false);
    platform(m,67.24,921,1261,164,51,3,false);
}

// Stepped formwork. Adjacent shutter sections meet along radial joints.
void casing(Builder& m,float a0,float a1,float r,float h0,float h1){
    int n=int(ceilf((a1-a0)*.393f));
    for(int j=0;j<n;j++){
        float a=lerp(a0,a1,(j+.5f)/n);
        float span=2.f*r*tanf(.5f*rad(a1-a0)/n);
        place(m,a,r,h0);
        float d=1003-r,H=h1-h0;
        Color shade=m.pick({0x858889,0x808285,0x888b8d,0x96989a,0x888b8d});
        m.box({0,d*.5f,-H*.5f},{span+.4f,d,H},shade,Casing);
        m.box({0,-.6f,-1.f},{span+1.1f,3.9f,3.3f},0x8d9497,Wall);
        if(j%4==1){
            m.box({span*.44f,-1,-H*.5f},{.91,1.79f,H},steel,Wall);
            for(float z=7;z<H;z+=53.f)m.box({span*.44f,-1.3f,-z},{2.8,2.1,1.4},stone,Wall);
        }
    }
}
// Service towers project inwards from the cast wall. Tops remain exposed in
// the near-vertical shot. Even the recessed door leaves are separate geometry.
void works(Builder& m,float a,float r,float h,float w,float height,int type=0){
    place(m,a,r,h);
    float d=1002-r;
    auto metal=[&](){return m.pick({0x4d5559,0x596366,0x73797a,0x666966,0x8b9094});};
    m.box({0,.5f*d,-.5f*height},{w,d,height},metal(),Shed);
    m.box({0,.5f*d,.4f},{w+3,d+4,3.3f},bright,Shed);
    m.box({0,.51f*d,2},{w*.84f,d*.9f,1.68f},graphite,Shed);
    float level=type==1?11.f:type==2?35.f:19.5f;
    float width=w*.41f;
    for(float side:{-1.f,1.f}){
        m.box({side*width,-2.6f,-.5f*height},{3.12f,5.9f,height+6},metal(),Shed);
        m.box({side*(width+1.68f),d*.5f,4.1f},{1.4,d+5,3.f},bright,Shed);
        if(type!=1)m.box({side*(width-2),-5.2f,-.5f*height},{1.8f,1.7f,height-9},graphite,Shed);
        if(type==2)m.box({side*(width+1),-5.4f,-.5f*height},{1.2f,2.3f,height+1},rail,Brass);
    }
    if(type==2||type==3)m.box({0,-.2f,-height*.52f},{w*.69f,2.4f,height*.88f},0x242c30,Shed);
    for(float z=3.f;z<height-8.f;z+=level){
        m.box({0,-2.8f,-z},{w*.93f,7.1f,2.11f},metal(),Shed);
        if(type==1||type==3){
            m.box({0,-7.1f,-z+3.5f},{w*.94f,1.1f,1.02f},bright,Shed);
            for(float x=-width;x<=width+.02f;x+=w*.205f){
                m.box({x,-6.5f,-z+1.5f},{.93f,1.12f,4.3f},metal(),Shed);
                if(type==1)m.box({x,-5.8f,-z-level*.44f},{1.3f,2.3f,level},steel,Shed);
            }
        }else{
            m.box({-width*.33f,-2.1f,-z-4.f},{.8f*w,3,3.24f},steel,Shed);
            if(m.rnd()<.48f)m.box({2,-5.7f,-z+1},{3.4,2,1.6f},0x5e6c69,Beacon);
        }
    }
    for(int k=0;k<round(w*d*.0056f);k++){
        float x=m.rand(-.35f,.35f)*w,y=m.rand(.081f,.903f)*d;
        float length=m.rand(3,12),z=m.rand(4,13);
        m.box({x,y,2.14f+z*.48f},{length,m.rand(4,16),z},metal(),Shed);
        if(m.rnd()<.41f)m.box({x+1,y,z+3.1f},{length*.77f,5.4f,1.81f},bright,Shed);
        if(m.rnd()<.067f)m.box({x+1,y,z+7.1f},{1.3f,1.8f,22},metal(),Shed);
    }
    if(type==3){
        m.box({0,d*.5f,-height-9},{w*.81f,d-1.f,18.f},graphite,Shed);
        for(float x:{-1.f,1.f})m.box({x*.24f*w,-1.5f,-height-6},{3.2f,7.f,2.21f},0x6c736b,Beacon);
    }
}
void cable(Builder& m,float a,float r,float top,float end,float width,bool carrier=false){
    place(m,a,r,top);
    float h=end-top;
    m.box({0,4,-h*.5f},{width,11.f,h},0x192226,Shed);
    for(float s:{-1.f,1.f})m.box({s*width*.38f,-2.8f,-h*.5f},{1.9f,3.6f,h},0x33383b,Shed);
    m.box({0,(990-r)*.47f,-8},{width*1.33f,991-r,18.f},0x313739,Shed);
    for(float z=2;z<h-2;z+=42.f)m.box({0,-2.f,-z},{width*1.03f,4.f,2},0x515759,Shed);
    if(carrier){
        m.box({2,-1,-h},{width*1.66f,23,12},0x404c51,Shed);
        m.box({3,-9,-h-4},{width,8.2f,2.1f},0x676f6c,Beacon);
    }
}
void quay(Builder& m){
    // A broad shadowed wall on either side of the service well.
    casing(m,-58,-47.1,966,933,1694);
    casing(m,-47.1,-34.84,963,875,1704);
    casing(m,-34.84,-28.84,975,1056,1666);
    casing(m,-28.84,-19.73,965,782,1861);
    casing(m,-19.73,-8.4,971,887,1677);
    casing(m,-8.4,-5.6,974,990,1582);
    casing(m,6.21,15.24,960,1023,1551);
    casing(m,8.,13.4,962,772,1058);
    casing(m,13.45,21.14,954,709,1610);
    casing(m,21.15,25.37,969,874,1821);
    casing(m,25.37,32.1,973,993,1552);
    casing(m,32.13,40.2,965,1251,1676);
    casing(m,40.2,56.34,974,1284,1416);
    // The central recessed access well with opposing balconies.
    for(auto q:initializer_list<V4>{{-.39,973,895,155},{-2.68,986,1038,153},
            {3.98,973,1135,121},{-2.3,974,1211,111},{-.39,970,1651,90},
            {-6.96,962,1844,83},{-6.93,961,1885,88}}){
        platform(m,q.x,q.y,q.z,q.w,995-q.y,5);
    }
    works(m,3.84,976,969,41,127,2);
    works(m,6.2,973,829,38,293,1);
    works(m,-5.18,959,724,33,244,0);
    works(m,-1.7,981,1214,32,296,2);
    works(m,1.76,978,1211,46,187,2);
    works(m,1.18,962,1468,41,163,3);
    for(float h:{901.f,988.f,1051.f,1127.f,1208.f,1290.f,1331.f,1412.f,1522.f,1669.f,1722.f,1948.f}){
        place(m,-2,971,h);
        m.box({0,11,-2},{112,21,3.1f},steel,Shed);
        m.box({m.rand(-45,45),-.8f,1.8f},{m.rand(2,6),2.7f,2.3f},0x707f82,Beacon);
    }
    // Black slits and suspended lifts have different lengths in each bay.
    cable(m,-40.12,947,1210,1688,11);
    cable(m,-32.97,951,1014,1866,20);
    cable(m,-26.9,954,1197,1459,9.1);
    cable(m,-17.12,946,1169,1535,12.6);
    cable(m,-9.35,932,712,1020,8.8,true);
    cable(m,-6.7,958,918,1744,11.7);
    cable(m,4.38,966,1090,1571,7.8);
    cable(m,22.54,940,731,1341,17);
    cable(m,32.16,936,1053,1636,13.7);
    cable(m,40.25,955,1341,1795,12.4,true);
    cable(m,54.71,935,1064,1566,16.7);
    struct Hall{float a,r,z,w,h; int kind;};
    for(auto p:initializer_list<Hall>{
        {-68,960,631,69,128,0},{-63.9,934,687,56,279,1},{-61,948,765,51,244,0},
        {-53.46,956,819,37,163,1},{-50.7,940,859,57,139,0},{-47.4,957,662,48,218,2},
        {-44.1,966,732,61,141,0},{-41.9,954,806,31,67,1},{-40.04,956,826,33,46,0},
        {-36,937,832,46,161,0},{-34.11,941,948,61,66,1},{-32.3,966,791,34,203,2},
        {-30.83,946,726,33,259,0},{-29.28,939,669,24,298,1},{-27.37,946,615,34,114,2},
        {-25.83,941,642,19,117,0},{-24.15,940,670,27,84,1},{-21.3,949,677,37,97,2},
        {-18.72,959,719,32,88,0},{-16.58,952,696,27,122,1},{-14.1,954,743,44,123,0},
        {-11.72,941,765,38,106,2},{-9.41,946,747,34,111,0},{-6.79,955,725,27,169,2},
        {8,968,757,37,153,2},{10.4,952,733,49,61,1},{12.54,948,679,32,97,0},
        {16.9,951,646,43,65,0},{18.1,948,669,21,113,2},{20.7,948,647,51,97,1},
        {22.9,952,682,49,137,2},{24.8,952,787,38,149,0},{27.31,946,868,33,109,1},
        {30.63,947,963,51,129,1},{32.94,944,1014,29,154,0},{34.8,931,1104,41,113,3},
        {38.58,958,1021,52,214,2},{38.52,943,1195,66,105,1},{42.28,951,1196,46,116,0},
        {47.73,953,1122,63,141,1},{51.48,937,1239,41,151,3},{55.3,945,962,32,276,2}})
        works(m,p.a,p.r,p.z,p.w,p.h,p.kind);
    platform(m,-41.46,942,865,191,41,9,true);
    platform(m,-15.37,937,875,173,48,10,false);
    platform(m,-15.01,949,1009,122,36,5,false);
    platform(m,9.42,932,912,82,49,6,false);
    platform(m,25.77,934,982,67,51,14,true);
    platform(m,-54.48,962,936,111,31,5,false);
}

void shoulders(Builder& m){
    // The sunny casting rises in three major steps. Between the columns are
    // service streets, cable grooves, two transfer roads and stair towers.
    struct Block{float a,b,r,top,bottom;};
    for(auto v:initializer_list<Block>{
        {56,62.3,975,1264,1755},{62.3,66,943,1164,1590},
        {66,70.1,933,1046,1750},{70.1,73.58,928,960,1532},
        {73.58,77.3,924,876,1342},{77.3,81.36,923,731,1342},
        {81.36,85.44,918,579,1346},{85.44,90.57,917,614,1520},
        {90.57,94.82,912,848,1640},{94.82,97.12,931,1023,1703},
        {97.12,103.26,918,1139,1843},{103.26,107.8,928,956,1645},
        {107.8,111.3,929,1075,1816},{111.3,119.4,917,1154,1869},
        {119.4,130.9,935,1230,1821},{130.9,137.3,941,1033,1492},
        {-132,-119,961,1210,1551},{-118,-113,979,986,1605},
        {-113,-106,943,904,1710},{-106,-97,935,891,1540},
        {-97,-92,919,656,1139},{-92,-84.22,916,605,1116},
        {-84.22,-79.1,927,623,1205},{-79.1,-72.4,946,688,1379},
        {-72.4,-67.6,968,761,1572},{-67.6,-63,980,1026,1595}})
        casing(m,v.a,v.b,v.r,v.top,v.bottom);
    struct Plant{float a,r,z,w,h;int type;};
    for(auto q:initializer_list<Plant>{
        {57.41,948,1024,29,260,3},{59.31,934,826,36,335,2},
        {61.13,950,1187,41,166,0},{61.53,952,856,23,149,3},
        {64.77,930,814,31,253,3},{66.5,946,793,39,94,0},{66.76,907,949,51,106,0},
        {67.82,939,728,21,74,1},{68.93,944,723,21,112,0},
        {70.21,949,557,29,162,1},{70.81,918,721,44,148,3},
        {72.91,928,608,24,293,2},{74.63,934,705,25,146,3},
        {75.68,959,591,18,105,1},{77.02,947,568,34,197,2},
        {78.41,917,480,47,152,3},{78.59,913,738,36,63,1},
        {79.84,926,448,32,103,2},{80.46,915,532,53,82,3},
        {81.58,917,474,28,75,1},{82.95,893,675,22,78,3},
        {82.72,904,643,31,89,1},{83.42,906,522,31,44,1},
        {86.68,906,502,24,63,0},{87.93,896,612,29,143,1},
        {85.31,878,912,37,97,1},{88.23,904,532,24,124,3},
        {88.93,901,592,23,129,1},{89.64,904,913,27,136,2},
        {90.53,902,611,27,242,1},{91.4,921,673,38,167,1},
        {91.86,921,529,32,144,3},{92.57,897,659,38,169,1},
        {92.72,915,645,49,144,0},{93.41,926,535,35,162,1},
        {93.95,893,731,26,83,2},{94.47,938,647,31,152,0},
        {94.43,899,904,33,73,0},{95.87,921,523,48,311,3},
        {96.06,904,739,51,173,0},{97.37,929,608,46,303,3},
        {98.61,945,634,39,255,0},{99.32,912,950,37,73,3},
        {100.22,948,668,27,233,1},{100.23,907,1022,47,38,0},
        {101.54,935,675,42,144,1},{102.13,938,831,34,101,0},
        {104.18,920,833,39,215,3},{105.58,929,718,33,219,2},
        {106.24,909,992,26,229,0},{107.46,944,770,23,209,2},
        {108.61,918,887,30,206,3},{109.71,906,900,23,270,0},
        {110.86,917,1003,30,164,2},{111.48,945,834,41,173,0},
        {112.92,914,925,29,132,3},{113.48,897,1092,30,166,0},
        {115.61,937,856,26,177,3},{117.51,949,978,41,135,3},
        {120.86,934,927,41,357,3},{123.45,920,998,31,289,1},
        {124.81,933,1100,33,268,0},{130,958,770,64,198,3},
        {64.54,904,1141,53,239,1},{66.34,917,1170,45,209,0},
        {71.09,907,1105,41,49,0},{82.56,903,1260,28,26,0},
        {89.16,897,1176,56,136,0},{92.61,893,1128,36,89,1},
        {94.71,884,1151,37,127,3},{107.46,913,1172,42,139,0},
        {115.79,913,1319,25,146,0},{116.31,894,1093,31,198,1},
        {-124,943,916,57,274,1},{-120.1,952,793,31,99,2},
        {-116.4,965,586,51,301,0},{-113,953,693,48,377,2},
        {-110.7,951,782,46,133,0},{-108.3,914,773,40,231,1},
        {-105.14,929,669,38,259,1},{-103,924,541,39,229,2},
        {-100.6,940,652,49,301,3},{-98.86,909,558,36,171,3},
        {-97,891,633,33,227,0},{-94.58,898,521,49,86,2},
        {-91.3,911,471,64,133,1},{-88.5,897,483,49,61,0},
        {-86,899,511,44,156,3},{-81.58,905,517,53,155,1},
        {-79,943,559,36,141,0},{-75.6,937,589,51,191,1},
        {-73.12,922,674,39,259,0},{-71.41,944,557,46,226,2},
        {-69.18,960,758,36,268,2},{-65.46,938,911,55,319,3},
        {-71.51,923,917,45,111,1},{-58.6,973,1066,31,137,0}})
        works(m,q.a,q.r,q.z,q.w,q.h,q.type);
    cable(m,70.43,917,681,873,8.6f,true);
    cable(m,96.74,903,991,1492,13.6f);
    cable(m,104.11,924,881,1357,8.6f);
    cable(m,114.07,893,975,1601,16.7f);
    cable(m,116.77,905,973,1568,8.5f);
    cable(m,-106.14,899,891,1593,10.4f,true);
    cable(m,-100.1,902,649,1430,8.4f);
    cable(m,-70.29,939,861,1584,10.88f);
    platform(m,83.51,891,818,54,42,2,false);
    platform(m,86.32,885,835,135,37,2,false);
    platform(m,76.24,905,970,46,41,1,false);
    platform(m,80.59,893,1228,99,39,2,false);
    platform(m,94.03,892,1088,93,45,3,false);
    platform(m,97.21,899,932,98,56,2,false);
    platform(m,107.14,894,974,108,71,2,false);
    platform(m,-97.72,889,658,79,56,11,true);
    platform(m,-91.07,911,556,86,53,11,false);
    platform(m,-77.81,921,1009,137,50,26,false);
    // Give neighbouring sectors stable details while the eastern towers are revised.
    m.rng.seed(64183);
    m.rng.discard(30831);
}

// The structural deck is modelled on the inner face of the analytic liner.
// A repeating set of ten floors ends in a wide movement joint. Steel bracing
// is installed only in some bays, leaving breaks in the projecting floor.
void staging(Builder& m){
    for(int j=-68;j<69;j++){
        float az=2.48276f*j+.54f;
        float a=rad(az),s=sinf(a);
        float stop=840;
        if(az< -116)stop=1175;
        else if(az< -95)stop=744;
        else if(az< -77)stop=531;
        else if(az< -61)stop=711;
        else if(az< -45)stop=859;
        else if(az< -32)stop=743;
        else if(az< -6)stop=629;
        else if(az< 6)stop=1013;
        else if(az< 20)stop=651;
        else if(az< 29)stop=781;
        else if(az< 42)stop=957;
        else if(az< 58.7f)stop=1287;
        else if(az< 68)stop=908;
        else if(az< 78)stop=618;
        else if(az< 97)stop=421;
        else if(az< 119)stop=843;
        else stop=923;
        float truss=m.rnd();
        bool east=az>=34.3f&&az<131.f;
        if(fabs(az)<92.f&&truss>.76f){
            place(m,az,986,62);
            float w=truss>.94f?2.1f:1.23f;
            m.box({21,5,-.5f*(stop-62)},{w,5,stop-62},0x667072,Deck);
        }
        for(int i=0;i<77;i++){
            float h=70.48f+10.88f*s*s+(i/10)*189.16f+18.241f*(i%10);
            if(h>stop)break;
            bool beam=i%2==0;
            if(!beam&&m.rnd()>(east?.36f:.07f))continue;
            if(m.rnd()<(east?.147f:.574f))continue;
            float span=m.rand(37.71f,44.2f);
            float r=east?m.rand(982.4,990.1):m.rand(987,992);
            float d=1000.f-r;
            float shift=clamp((h+236.f)*(992.5f-r)/1840.f,.63f,6.3f);
            place(m,az,r,h-shift);
            Color color=m.pick({0x737579,0x797e81,0x5c6768,0x65676a,0x909391});
            m.box({0,d*.51f,-.41f},{span,d,beam?1.84f:1.15f},color,Deck);
            if(beam && m.rnd()<.78f){
                m.box({0,-.32f,-1.57f},{span+1,1.71f,1.68f},0x374248,Deck);
                m.box({0,-.51f,.36f},{span+2,1.35f,1.28f},0xb1b6af,Deck);
            }
            if(m.rnd()<(east?.65f:.41f)){
                float x=m.rand(-17,17);
                m.box({x,.386f*d,1.8f},{m.rand(3.6,16.1),d*.48f,m.rand(3.1f,6.67f)},m.pick({steel,graphite,stone}),Deck);
                if(x<0)m.box({x+2,.142f*d,4.36f},{9,1,1.14f},bright,Deck);
            }
            if(truss<.13f||m.rnd()<.117f){
                float z=beam?17.1f:15.61f;
                m.beam({-20,0,.9f},{18.6,3,z},2.f,steel,Deck);
                m.beam({18.6,1,.9f},{-20,3,z},1.52f,0x555b5b,Deck);
                m.box({19.1,1,z*.5f},{1.3,2,z},0x667073,Deck);
            }
            if(m.rnd()<.31f)m.beam({16.61,0,-2},{16.61,d,-10},1.84f,0x262e32,Deck);
            if(m.rnd()<(east?.023f:.067f))
                m.box({m.rand(-13,13),-1.1f,.5f},{m.rand(2.4f,10.31f),1.8f,1.2f},0x87918a,Beacon);
        }
    }
    for(float angle:{-117.3f,-101.2f,-64.96f,-52.4f,-44.8f,-24.1f,-2.83f,17.66f,37.81f,58.6f,72.8f,92.6f,112.f,130.f}){
        float radius=m.rand(968.6,975.3);
        bool east=angle>=36.f&&angle<=64.f;
        float stop=east?1096.f:m.rand(566,785);
        place(m,angle,radius,66);
        float stretch=m.rand(13,28);
        for(float z=0;z<stop;z+=183.2f){
            if(m.rnd()<.34f)continue;
            for(float s:{-1.f,1.f}){
                m.box({s*stretch*.46f,13,-z-57},{4.61,27,114.8f},0x282d32,Deck);
                m.box({s*stretch*.46f,-1,-z-57},{2.13,2.11f,115.6f},0x777d83,Deck);
                for(int i=0;i<4;i++){
                    float dz=-z-27.3f*i;
                    m.box({0,8,dz},{stretch,23,1.75f},steel,Deck);
                    m.beam({s*stretch*.45f,0,dz},{-s*stretch*.45f,0,dz-26.1f},1.61f,steel,Deck);
                }
            }
            m.box({11,11,-z-112},{stretch+28,26,6.5f},0x545b62,Deck);
            m.box({11,-2,-z-112},{stretch+28,1.44f,2.26f},bright,Deck);
        }
    }
}
// Open maintenance shafts and winch sheds below the casting forms.
void lowerDocks(Builder& m){
    struct Crane { float a,r,h,w; int n; };
    for(auto q:initializer_list<Crane>{
        {-131.4,922,486,43,12},{-127.7,901,398,62,19},{-123.8,888,476,52,15},
        {-119.36,909,566,72,19},{-116.51,935,772,28,13},{-112.93,909,832,49,13},
        {-107.95,909,580,39,9},{-106.4,923,769,29,14},
        {-70.38,908,765,38,9},{-67.44,925,752,52,11},{-62.97,938,769,48,15},
        {-60.21,903,946,52,16},{-58.3,941,905,38,16},{-55.76,946,970,45,17},
        {-52.37,953,889,55,9},{-49.88,947,1173,37,9},{-47.62,936,1041,27,10},
        {-6.1,975,947,22,9},{-.17,968,1159,39,14},{1.94,957,1051,22,11},
        {33.6,927,935,29,14},{37.85,919,881,41,11},{39.54,928,921,33,13},
        {42.2,902,1053,49,8},{46.74,927,1097,24,9},{52.88,903,1113,36,11},
        {138.92,917,808,61,12},{145.4,911,1226,56,12},{-149.6,940,863,51,14},
        {-136.01,904,1083,48,9}}){
        place(m,q.a,q.r,q.h);
        float d=992.f-q.r;
        float dz=m.rand(23.f,39.f);
        float len=q.n*dz;
        m.box({0,d-5,-len*.49f},{q.w*.96f,15,len},graphite,Shed);
        for(float s:{1.f,-1.f}){
            m.box({s*q.w*.46f,.29f*d,-len*.48f},{.112f*q.w,.761f*d,len+32},graphite,Shed);
            m.box({s*q.w*.46f,-8,-len*.5f},{2.14,4.64f,len+4},steel,Shed);
        }
        for(int k=0;k<q.n;k++){
            float z=-dz*k;
            bool open=m.rnd()<.39f;
            m.box({0,.45f*d,z},{q.w,.981f*d,3.12f},steel,Shed);
            m.box({0,-1.6f,z-5.1f},{q.w*.973f,3,8.6f},graphite,Deck);
            if(open){
                m.beam({-.39f*q.w,-3,z},{.39f*q.w,-3,z-.91f*dz},2.9f,steel,Wall);
                m.beam({.42f*q.w,-3,z},{-.45f*q.w,-3,z-.87f*dz},1.9f,steel,Wall);
            }
            if(q.a< -114.f && q.a> -130.9f){
                bool lit=m.rnd()<.273f;
                m.box({0,6.71f,z-6.2f},{q.w*.71f,d*.17f,9.f},lit?0x727b7d:0x353b40,Beacon);
                if(lit)m.box({-4,-1.f,z-7.1f},{q.w*.43f,1.7f,4},0x959586,Beacon);
            }else if(m.rnd()<.253f){
                m.box({m.rand(-8,8),-2,z-1.3f},{m.rand(2,7),4.3f,2.8f},0x6c7676,Beacon);
            }
            if(m.rnd()<.73f){
                float x=m.rand(-.31,.18)*q.w;
                m.box({x,-3,z+3.f},{q.w*.391f,m.rand(6,19),8},stone,Shed);
                m.box({x+4,-6,z+6.f},{q.w*.223f,7,4.71f},steel,Shed);
            }
        }
    }
    struct Rack {float a,r,h,w,d;int lamps;};
    for(auto q:initializer_list<Rack>{
        {-61.39,891,1269,117,65,16},{-63.3,909,1037,91,59,4},{-64.3,934,797,173,55,5},
        {-56.9,909,976,94,73,6},{-58.21,888,1362,55,85,9},{-52.27,946,1194,136,41,7},
        {-67.1,922,820,105,58,5},{-79,901,980,181,58,45},{-81,912,1006,112,56,13},
        {-78.5,908,1118,103,62,6},{-98.7,889,860,81,65,6},{-97.21,888,606,51,63,2},
        {-96.3,862,579,54,70,23},{-111.42,887,790,129,69,11},{-105.54,886,895,157,55,4},
        {-115.11,891,1235,86,86,4},{-122.7,891,873,65,52,4},{-121.3,918,1318,71,66,8},
        {-128.33,883,1294,63,74,8},{-136.37,911,1555,76,59,3},{-140.3,925,1659,61,64,3},
        {-49.16,917,1226,67,58,4},{-40.3,954,1172,124,42,2},
        {-31.05,942,1487,72,45,4},{-3.46,961,1400,104,38,2},
        {-6.1,956,1822,69,34,9},{.26,957,1587,96,28,5},
        {31.4,942,1619,51,51,2},{48.1,921,1432,72,66,7},{42.62,911,1309,59,73,6},
        {136.61,913,1421,62,61,7},{146.72,916,1588,52,72,6}}){
        place(m,q.a,q.r,q.h);
        m.box({0,.47f*q.d,-6},{q.w,q.d,11},graphite,Shed);
        for(float s:{-1.f,1.f}){
            m.beam({s*q.w*.39f,-1,-1},{s*q.w*.39f,q.d,31.f},3.26f,steel,Wall);
            m.box({s*q.w*.44f,q.d*.46f,8},{1.91f,q.d,11},0x797e7c,Wall);
            m.box({s*q.w*.398f,-1,9},{2,4,19},steel,Wall);
        }
        for(int i=0;i<.158f*q.w;i++){
            float x=m.rand(-.49,.49)*q.w,y=m.rand(.1,.96)*q.d;
            float h=m.rand(5,28);
            m.box({x,y,h*.5f},{m.rand(3.1,16.3),m.rand(11,27),h},m.pick({graphite,stone,bright}),Shed);
            if(m.rnd()<.51f)m.box({x+2,y-8,h+1},{1.88f,1.91f,m.rand(6,43)},steel,Wall);
            if(m.rnd()<.29f)m.box({x+4,y-5,h-1},{5.7f,10,5},rail,Brass);
        }
        for(int i=0;i<q.lamps;i++){
            float x=m.rand(-.49,.49)*q.w,y=m.rand(-.21,.31)*q.d;
            float h=m.rand(-3,18);
            float d=m.rand(1.4f,5.24f);
            m.box({x,y,h*.43f},{d*.55f,2,h+4},graphite,Wall);
            m.box({x,y,h},{d,d*.86f,d*.82f},m.pick({0x949d95,0xb4b0a5,0xd1b797,0x839194,0xe8e5d9}),Beacon);
        }
    }
    cable(m,-113.3,893,735,1530,8.1,true);
    cable(m,-41.14,933,1184,1651,7.41,false);
    cable(m,-33.06,926,1177,2161,6.64,false);
    cable(m,-29.57,952,1196,1386,8,true);
    cable(m,44.93,906,1366,1924,12,true);
    cable(m,133.3,905,1102,1683,8,true);
}

void easternService(Builder& m){
    struct Rail {float a,r,z0,z1;};
    for(auto q:initializer_list<Rail>{
        {63.62,918,854,1193},{76.57,907,860,1376},
        {85.62,898,548,1609},{97.9,896,1131,1803}}){
        place(m,q.a,q.r,q.z0);
        float len=q.z1-q.z0;
        for(float s:{-1.f,1.f}){
            m.box({s*3.66f,-.7f,-len*.5f},{3.6f,5.7f,len},0xd3ad7e,Brass);
            m.box({s*5.1f,-3.6f,-len*.5f},{.7f,.61f,len},0xf3d9b1,Brass);
            m.box({s*6.17f,4,-len*.5f},{1.2f,5.1f,len},graphite,Wall);
        }
        for(float z=9;z<len;z+=49.61f){
            m.box({0,7,-z},{16,20,3.1f},0x474949,Wall);
            for(float s:{-1.f,1.f})m.box({s*6.f,-1,-z},{2.7f,5,4.5f},0xb9a284,Brass);
        }
        float box=q.a<68.f?46.f:q.a<80.f?242.f:q.a<90.f?301.f:19.f;
        m.box({0,-3.1f,-box},{23,12.7f,27.f},0xa19178,Brass);
        for(int i=0;i<4;i++){
            m.box({0,-10,-box-5.41f*i+8.f},{13,1.77f,3},0x67594c,Shed);
            m.box({3,-9,-box+3.71f*i},{13,4,1.4f},0xe9cea7,Brass);
        }
    }
    for(float a:{64.81f,68.42f,73.17f,85.31f,92.1f,97.31f,103.84f,109.6f}){
        float r=a<69.f?894.f:881.f;
        float h=a<69.f?1138.f:a<76.f?1062.f:a<88.f?848.f:a<103.f?1073.f:1196.f;
        place(m,a,r,h);
        for(int j=0;j<39;j++){
            float x=m.rand(-30,36),y=m.rand(-1,27),z=m.rand(1.f,14);
            m.box({x,y,z*.5f},{m.rand(2,7),m.rand(3,17),z},m.pick({steel,stone,bright,graphite}),Shed);
            if(m.rnd()<.21f)m.box({x,y,z+3.2f},{2,2,m.rand(4,18)},steel,Wall);
        }
        m.box({0,24,-2.f},{76,57,7},steel,Shed);
        for(float x:{-29.f,-9.f,11.f,31.f}){
            m.beam({x,-3,-4},{x,46,-44},2.3f,graphite,Shed);
            m.box({x,0,3.12f},{2.21f,3.1f,11.7f},stone,Shed);
        }
        m.box({0,-.5f,8},{76,2,1.51f},bright,Wall);
    }
}
}
