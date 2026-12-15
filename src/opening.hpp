// Parked survey party and the vehicles climbing to the second pass.
void baseCamp(Builder &m){
    beaconStation(m,V3{-32.69f,-2678.f,-562.13f},10.34f,0,9);
    m.begin(0,6.3f);
    // External lift and service stair in the shadow of the near dish.
    m.basis({-28.76f,-2685.29f,-577.04f},-.182f);
    m.box({3.11f,3.76f,7.064f},{4.7f,3.16f,1.049f},0x2c3942);
    m.beam({2.8f,-.5f,7.58f},{6.47f,1.08f,7.106f},.289f,0x434e5b);
    for(int j=0;j<6;j++){
        float x=2.729f+.71f*j;
        m.beam({x,-.44f,7.64f},{x+.369f,-.44f,8.47f},.08f,0x718289);
        m.beam({x+.71f,-.44f,7.64f},{x+.369f,-.44f,8.47f},.08f,0x718289);
    }
    m.box({-.29f,.56f,4.02f},{4.91f,3.82f,8.51f},0x1d2b35);
    for(float side:{-1.f,1.f})for(float y:{-1.86f,1.23f}){
        m.box({side*2.51f,y,4.32f},{.19f,.27f,9.02f},0x53616b);
        for(int j=0;j<5;j++){
            float z=.12f+1.73f*j;
            m.beam({side*2.54f,y,z},{side*2.54f,-y,z+1.62f},.086f,0x798186);
        }
    }
    for(int j=0;j<6;j++){
        float z=.19f+1.63f*j;
        m.box({0,-.39f,z},{5.34f,3.32f,.173f},0x56636b,Zinc);
        m.box({0,-1.97f,z+.531f},{5.34f,.083f,.052f},0x849399,Zinc);
        for(float x:{-2.53f,-1.23f,0.f,1.31f,2.5f})
            m.box({x,-1.96f,z+.32f},{.073f,.08f,.62f},0x839297,Zinc);
    }
    // Cantilevered landings on the lift, inside the service ring.
    for(float z:{.83f,3.581f,5.873f}){
        m.box({2.72f,.37f,z},{1.9f,2.86f,.263f},0x51575a);
        m.beam({2.38f,-.79f,z-1.36f},{3.48f,-.79f,z-.11f},.18f,0x37414b);
        m.beam({2.38f,1.01f,z-1.36f},{3.48f,1.01f,z-.11f},.18f,0x37414b);
    }
    for(V4 pose:{V4{20.39,-2714.73,.59f,.297f},V4{30.31,-2717.78,-.061,.318},V4{34.78,-2721.16,.097,.379}}){
        m.basis({pose.x,pose.y,-577.03f},pose.z,0,pose.w);
        m.X*=pose.x<24.f?.951f:pose.x<32.f?1.058f:.979f;
        m.Y*=pose.x<24.f?.82f:pose.x<32.f?.77f:.689f;
        fleet::dumper(m,true,true);
        m.box({1.16f,0,6.89f},{11.36f,5.63f,.41f},0x818c93,Frost);
        m.box({-5.61f,0,6.74f},{2.48f,5.59f,.971f},0x63717a);
        // Snow caps, diagonal ribs and a short skirt above the running gear.
        for(float side:{-1.f,1.f}){
            m.box({1.34f,side*3.07f,3.34f},{13.83f,.22f,.37f},0x425264);
            m.box({-5.28f,side*2.91f,5.43f},{1.74f,.154f,3.13f},0x61737e);
            m.beam({-4.59f,side*3.16f,3.61f},{7.18f,side*3.16f,3.61f},.194f,0x727d88);
            for(int j=0;j<9;j++){
                float x=-4.08f+j*1.314f;
                m.beam({x+.451f,side*3.1f,3.95f},{x+.063f,side*3.1f,6.91f},.24f,0x72828d);
            }
            for(float x:{-5.2f,-2.19f,2.77f,5.76f}){
                m.pipe({x,side*2.807f,1.49f},{x,side*2.872f,1.49f},.81f,0x757b80,Zinc,16);
                m.pipe({x,side*2.866f,1.49f},{x,side*2.926f,1.49f},.694f,0x323c42,Steel,14);
                m.pipe({x,side*2.918f,1.49f},{x,side*2.972f,1.49f},.293f,0xadac9a,Zinc,10);
            }
        }
    }
    for(V4 pose:{V4{19.99,-2717.5,.12,.356},V4{24.62,-2718.63,.062,.369},V4{29.59,-2721.17,.203,.392}}){
        m.basis({pose.x,pose.y,-577.03f},pose.z,0,pose.w);
        fleet::rover(m,true);
        m.light({-2.53f,0,1.2f},{-1,0,-.3f},3.4f,.48f);
    }
    V2 people[]={{17.83f,-2717.85f},{18.08f,-2718.f},{18.74f,-2717.69f},{22.46f,-2717.85f},
        {25.5f,-2719.64f},{25.69f,-2719.78f},{26.05f,-2719.64f},{27.89f,-2722.12f},
        {31.32f,-2722.48f},{31.62f,-2722.6f},{32.16f,-2722.83f}};
    for(V2 p:people){
        m.basis({p.x,p.y,-577.015f},m.rand(-3.1f,3.1f),0,m.rand(.338f,.381f));
        fleet::attendant(m,m.rand(-.172f,.194f));
    }
    // Broken slate at the foot of the first escarpment.
    auto seed=m.rng;
    for(int j=0;j<157;j++){
        float x=m.rand(-22,57),y=m.rand(-2712.f,-2701.6f);
        float size=m.rand(.22f,1.23f)*(j%7?.34f:.91f);
        if(j==0){x=15.68f;y=-2711.62f;size=1.33f;}
        if(j==1){x=-5.92f;y=-2719.62f;size=.66f;}
        if(j==2){x=7.76f;y=-2703.21f;size=1.61f;}
        if(j==3){x=6.71f;y=-2704.38f;size=1.03f;}
        if(j==4){x=39.24f;y=-2701.84f;size=1.026f;}
        if(j==5){x=11.06f;y=-2704.16f;size=2.16f;}
        if(j==6){x=8.47f;y=-2704.16f;size=2.f;}
        if(j==7){x=43.01f;y=-2701.67f;size=1.12f;}
        if(j>7 && fabsf(x-27.f)<10.76f && y< -2709.4f)size*=.21f;
        if(j>7 && x>20.f && y> -2709.4f)size*=1.19f;
        float z=-577.021f;
        if(j==2||j==3)z=-576.31f;
        if(j==5||j==6)z=-576.45f;
        if(j==4||j==7)z=-576.25f;
        for(int i=0;i<14;i++){
            float r=size*(i==0?.82f:m.rand(.036f,.464f));
            float a=m.rand(-.67f,.64f);
            float spread=j==5||j==6?.23f:1.f;
            float lift=(j==5||j==6)?(i==0?.733f:.311f):0.f;
            m.basis({x+spread*size*m.rand(-1.83f,1.83f),y+size*m.rand(-.52f,.53f),z+.061f*r+lift},a,0,r);
            m.X.z=m.rand(-.34f,.34f)*r;
            m.Y.z=m.rand(-.41f,.36f)*r;
            // Five unequal sides form a fractured piece of shale, buried in the snow.
            float h=m.rand(.19f,.68f);
            V3 top={m.rand(-.28f,.24f),m.rand(-.17f,.26f),h};
            V3 ring[5];
            for(int j=0;j<5;j++){
                float p=2*PI_F*j/5+m.rand(-.24f,.24f);
                ring[j]={cosf(p)*m.rand(.54f,1.01f),sinf(p)*m.rand(.32f,.67f),m.rand(.06f,.69f)*h};
            }
            for(int j=0;j<5;j++){
                V3 a=ring[j],b=ring[(j+1)%5];
                m.tri(top,a,b,0x424d54,Rock);
                m.face(a,a*1.63f-V3{.18f,.04f,1.23f},b*1.63f-V3{.18f,.04f,1.23f},b,0x424d54,Rock);
            }
        }
    }
    for(V3 ledge:{V3{-5.96f,-2719.6f,.942f},V3{8.21f,-2703.43f,1.98f},
                  V3{10.27f,-2704.09f,2.02f},V3{40.02f,-2703.28f,1.31f}}){
        for(int i=0;i<41;i++){
            float r=ledge.z*m.rand(.071,.526);
            float x=m.rand(-1.54f,1.41f)*ledge.z;
            float z=ledge.x<0?-.153f:ledge.x>30.f?.196f*ledge.z:.51f*ledge.z;
            m.basis({ledge.x+x,ledge.y+m.rand(-.63f,.63f)*ledge.z,-577.f+z+.26f*r},m.rand(-.51f,.51f),0,r);
            m.X.z=m.rand(-.21f,.76f)*r;
            m.Y.z=m.rand(-.57f,.37f)*r;
            m.box({0,0,0},{1.41f,1.f,m.rand(.224f,.63f)},0x434d51,Rock);
        }
    }
    m.rng=seed;
    m.finish();
    m.begin(0,11.91f);
    // Grade and spacing derived by pass_fit.py. Tangent and normal orient
    // each vehicle's chassis to the ploughed surface before applying motion.
    for(float x:{-29.91f,-12.22f,12.36f,76.41f}){
        float scale=.529f;
        m.basis({x,-2498.55f+x*.143f,-541.11f+x*.2537f},atanf(.143f)+PI_F,28,scale);
        m.X.z=-scale*.2537f/sqrtf(1+.143f*.143f);
        m.X=simd_normalize(m.X)*scale;
        m.Z=simd_normalize(simd_cross(m.X,m.Y))*scale;
        m.Y=simd_normalize(simd_cross(m.Z,m.X))*scale;
        fleet::dumper(m,true,true);
        m.box({1.21f,0,6.91f},{10.91f,5.71f,.31f},0x475461,Frost);
    }
    m.finish();
}
