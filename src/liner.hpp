#include "galleries.hpp"
void buildLiner(Builder &m){
    m.begin(20.f,54.5f);
    // Keep the other machine models on the same random sequence as B61.
    auto saved=m.rng;
    saved.discard(18903);
    pit::guides(m);
    pit::catwalks(m);
    pit::quay(m);
    pit::shoulders(m);
    pit::staging(m);
    m.basis({0,982,0});
    m.box({0,2,6},{154,72,25},0x343d40,Wall);
    for(int j=0;j<39;j++) {
        float h=m.rand(8,39);
        m.box({m.rand(-66,66),m.rand(-31,38),h*.52f+9},{m.rand(2,24),m.rand(4,21),h},m.pick({0x525f65,0x535b60,0x758082}),Wall);
    }
    // Narrow maintenance road and steel cap on the exposed side.
    for(int k=-47;k<=47;k++){
        float a=k*PI_F/96;
        m.basis({sinf(a)*1004.f,cosf(a)*1004.f,0},-a);
        m.box({0,0,2.4f},{33.3f,13.6f,6},0x475158,Wall);
        m.box({0,-6.f,6.14f},{33.3f,1.1f,1.57f},0x969393,Wall);
        m.box({0,-5.f,8.9f},{33.3f,.43f,.64f},0x9b9182,Wall);
        for(int u=-2;u<=2;u++)m.box({u*7.f,-5,7.2f},{.73f,.62f,3.6f},0x808284,Wall);
        if(k%4==0)m.box({-1,1,7},{9,6,4.4f},0x596467,Wall);
    }
    m.basis({0,958,0});
    for(float s:{-1.f,1.f}){
        for(int k=0;k<5;k++){
            float x=s*(21+11*k);
            m.box({x,0,-86},{7,16,219},0x54575a,Wall);
            for(float z=-178.f;z<13;z+=19.f)m.box({x,-9,z},{11,6,4.1f},0x8e8d80,Wall);
        }
    }
    // Trussed winches on the three exposed shoulders of the rim.
    auto capstan=[&](float x,float R,float height,float lean){
        float y=R>1080.f?50.6f:34.9f;
        m.basis({x,-R,y},atanf(x/R),0,.814f);
        Color steel=0x566168,cap=0x737e82;
        m.box({0,0,1.4f},{13.1f,10.2f,2.8f},steel,Wall);
        m.box({0,0,4.6f},{8.4f,7.1f,4.6f},cap,Wall);
        for(float side:{-1.f,1.f}){
            for(float front:{-1.f,1.f})
                m.beam({side*4,front*3,3},{side*3+lean,front*2,height},.84f,steel,Wall);
            for(int k=0;k<6;k++){
                float a=k/6.f,b=(k+1)/6.f;
                m.beam({side*3+a*lean,-2.f,3+a*(height-3)},{-side*3+b*lean,-2.f,3+b*(height-3)},.55f,cap,Wall);
                m.box({a*lean,0,3+a*(height-3)},{7.3f,4.9f,.51f},steel,Wall);
            }
        }
        m.box({lean,0,height},{9.5f,6.1f,1.9f},cap,Wall);
        m.box({lean+1.4f,-1.2f,height+1.6f},{5.8f,3.2f,2.31f},0x3e4547,Wall);
        m.box({lean+3.7f,-3,height+2.f},{.55f,.56f,.44f},0xe29379,Beacon);
        m.beam({lean,1.7f,height},{15.11f,7.6f,height*.77f},1,steel,Wall);
        m.beam({15.11f,7.6f,height*.77f},{15.11f,7.6f,3},.23f,steel,Wall);
    };
    capstan(201.91f,1068.36f,28.73f,4.6f);
    capstan(184.2f,1110.17f,16.7f,4.3f);
    // Mobile heads on the lip of the well. Each frame straddles the drop
    // and reaches into the shaft. The cables hang below the level of the rim.
    auto wheelhouse=[&](float x,float y,float yaw,bool east){
        m.basis({x,y,.13f},rad(yaw),0,east?.89f:1.f);
        Color steel=0x485862,cap=0x818d8f;
        m.box({0,0,1.48f},{11.44f,6.39f,2.96f},steel,Wall);
        m.pipe({0,0,2.91f},{0,0,4.7f},3.66f,0x374449,Wall,16);
        m.box({0,0,5.18f},{12.61f,6.23f,1.42f},steel,Wall);
        for(float s:{-1.f,1.f}){
            float h=east?13.61f:17.31f;
            float width=east?7.36f:5.71f;
            V3 pin={width*s,0,h};
            for(float d:{-1.f,1.f}){
                m.beam({2.7f*s,2.1f*d,5},pin+V3{0,d,0},1.16f,cap,Wall,.66f);
                m.beam(pin+V3{0,d,h*.061f},{s*23.3f,d*1.8f,6.1f},.103f,0x8496a3,Wall);
                m.beam(pin+V3{0,d,h*.061f},{-width*s,d,h},.091f,steel,Wall);
                for(int k=0;k<4;k++){
                    float u=.21f*k;
                    m.beam({s*lerp(2.7f,width,u),2*d,lerp(5,h,u)},
                           {s*lerp(2.7f,width,u+.21f),-1*d,lerp(5,h,u+.21f)},.26f,cap,Wall);
                }
            }
            m.box(pin,{1.91f,3.1f,3.11f},cap,Wall);
            m.box(pin+V3{0,0,1.64f},{1.13f,1.26f,.34f},s<0?0xc65e4f:0xc1bfb2,Beacon);
            for(float z:{4.f,6.3f}){
                m.beam({-20.37f,1.72f*s,z},{1,1.72f*s,z},.49f,steel,Wall);
                m.beam({1,1.72f*s,z},{25.73f,1.72f*s,z+1.3f},.57f,cap,Wall);
            }
            for(int i=0;i<20;i++){
                float x=-20.f+i*2.21f,h=4.f+.053f*max(0.f,x);
                m.beam({x,1.72f*s,h},{x+2.2f,1.72f*s,h+2.4f},.253f,steel,Wall);
                m.beam({x,-1.72f,h+2.4f},{x,1.72f,h+2.4f},.281f,cap,Wall);
                m.beam({x,1.72f*s,h},{x,1.72f*s,h+2.4f},.31f,cap,Wall);
            }
            m.box({-15.31f,s,6.6f},{6.41f,3.f,3.13f},steel,Wall);
            m.pipe({25.41f,1.1f*s,6.31f},{25.41f,1.1f*s,-35.2f},.101f,cap,Wall,5);
            m.box({19.1f,s*1.79f,8.26f},{1.27f,1.43f,1.83f},cap,Wall);
        }
        m.pipe({25,-2.14f,5.7f},{25,2.14f,5.7f},2.42f,0x37484e,Wall,10);
    };
    wheelhouse(-177.31f,-988.74f,17.67f,false);
    wheelhouse(267.86f,-968.61f,49.81f,true);
    // Diagonal access ramp between the two eastern winches.
    m.basis();
    V3 low={186.17f,-1102.f,52.91f},high={201.81f,-1067.f,42.66f};
    for(float s:{-1.f,1.f}){
        V3 off={s*3.29f,-s*1.31f,0},up={0,0,2.44f};
        m.beam(low+off,high+off,.66f,0x506268,Wall);
        m.beam(low+off+up,high+off+up,.41f,0x75818a,Wall);
        for(int i=0;i<14;i++){
            V3 p=low+(high-low)*(i/14.f);
            m.beam(p-off,p+off,1.11f,0x343e44,Wall,.29f);
            m.beam(p+off,p+off+up,.31f,0x647278,Wall);
            m.beam(p+off,p+off+up+(high-low)*(1.f/14),.22f,0x47505b,Wall);
        }
    }
    pit::lowerDocks(m);
    pit::easternService(m);
    m.rng=saved;
    m.finish();
}
void pitTransit(Builder& m){
    m.begin(22.f,52.f);
    constexpr float span[]={6.1f,5.7f,4.35f,5.01f,4.76f,4.78f,5.2f,4.63f,5.47f,5.97f,3.85f,4.72f,5.17f};
    for(int a=0;a<13;a++){
        m.basis({},0,31+a,span[a]/17.4f);
        m.box({0,0,0},{4,14,4},0xaeb7bb,Frost);
        m.box({0,0,3},{3.1f,7,1.8f},0x697477,Zinc);
        m.box({0,3.2f,3.52f},{2.7,2.77,1.3},0x31393e,Window);
        for(float side:{-1.f,1.f}){
            m.box({0,side*5.6f,.2f},{15,2.4,2},0xc4c6bb,Frost);
            for(float x:{-1.f,1.f}){
                m.pipe({x*6,side*6,-1},{x*6,side*6,1.8f},2.7,0x98a5a8,Frost,6);
                m.pipe({x*6,side*6,1.86f},{x*6,side*6,2.04f},1.82f,0x3d484d,Rubber,8);
                m.box({x*6,side*6,2.2f},{1.2,1.3,.8},0xb6c1b6,Beacon);
            }
        }
    }
    // Preserve the random streams for the separately built ground equipment.
    m.rng.discard(20);
    m.finish();
}

// On the far lip a hoist hall bridges the rings and the glacier. This model
// is first visible from above when the frame clears the opposite rim.
void rimHeadworks(Builder& m){
    m.begin(45.f,54.5f);
    m.basis({4.f,992.f,0},.015f);
    const Color iron=0x273337, frost=0xbdc7c6, dark=0x131e29, grey=0x617177;
    for(float s:{-1.f,1.f}){
        m.tri({108*s,-4,21},{253*s,-27,6},{106*s,39,24},frost,Frost);
        m.tri({111*s,48,18},{303*s,-48,2},{251*s,-25,6},iron,Steel);
        m.beam({88*s,28,29},{287*s,-39,3},8,iron);
    }
    m.box({0,37,23},{235,108,52},iron);
    m.box({0,126,29},{174,98,64},grey);
    m.box({0,132,64},{167,90,6},0x717e81,Steel);
    m.box({4,87,44},{185,41,29},dark);
    for(int k=-6;k<7;k++){
        float x=k*12.1f;
        m.box({x,133,68},{3,86,3},k%3?grey:iron);
        m.box({x,127,69.7f},{9,5,3},iron);
        m.box({x,157,69.7f},{10,5,3},grey);
    }
    for(float s:{-1.f,1.f}){
        m.beam({s*111,-19,49},{s*85,171,64},11.f,dark);
        m.beam({s*114,-18,54},{s*88,171,70},3.f,frost);
        m.box({s*113,-23,9},{61,42,23},dark);
        m.box({s*116,-35,25},{52,19,9},iron);
        m.box({s*136,-12,17},{26,29,24},grey);
        m.beam({s*136,-5,28},{s*336,-61,3},13.f,iron);
        m.beam({s*137,-3,28},{s*257,-30,3},8.f,frost);
        m.box({s*45,76,64},{37,26,14},grey);
        m.pipe({s*45,76,69},{s*45,76,83},12.f,iron,Steel,12);
        m.pipe({s*45,76,83},{s*45,76,84},8.f,grey,Steel,12);
    }
    m.box({-51,-59,7},{111,37,18},dark);
    m.box({68,-42,5},{98,22,12},iron);
    for(int i=0;i<11;i++){
        float x=20.6f*i-109.f;
        m.box({x,-49,18},{17,23,8},i%4?iron:grey);
        m.box({x,-58,22},{18,2,2.2f},i%3?grey:frost);
    }
    m.pipe({90,157,58},{92,177,99},7.f,iron,Steel,9);
    m.beam({90,180,96},{-131,188,66},5,iron);
    m.beam({127,76,28},{86,193,46},10,iron);
    for(int i=0;i<114;i++){
        float x=m.rand(-106,106);
        float y=m.rand(-12,58);
        float h=m.rand(5,18);
        m.box({x,y,50.f+.5f*h},{m.rand(5,19),m.rand(6,17),h},m.pick({iron,dark,grey}));
        if(i%4==0)m.box({x,y,50.f+h},{m.rand(7,22),4,2.5f},frost);
    }
    for(float x:{-76.f,-16.f,26.f,63.f}){
        m.box({x,11,52},{9,103,8},dark);
        m.beam({x,58,76},{x,-36,23},4,grey);
        for(int j=0;j<8;j++)m.box({x,51-j*12.f,58},{16,3.2f,4},j%2?grey:iron);
    }
    m.finish();
}
