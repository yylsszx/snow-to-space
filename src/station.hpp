// Icosahedral radome, service deck and the four-column substructure.
void beaconStation(Builder &m,V3 point,float radius,float start,float end){
    m.begin(start,end);
    m.basis(point,0,0,radius/6.61f);
    V3 points[12]={{0,0,1},{0,0,-1}};
    for(int i=0;i<10;i++){
        float angle=i*PI_F/5.f+(start>0.f?0.f:.06f);
        points[i+2]={.89442719f*cosf(angle),.89442719f*sinf(angle),i%2?.4472136f:-.4472136f};
    }
    if(start>0.f){
        // Fixed orientation from the measured panel joints (radome_fit.py).
        for(auto &q:points)q=V3{
             .9821398f*q.x+.1880996f*q.y-.0044634f*q.z,
            -.1881412f*q.x+.9815435f*q.y-.0342831f*q.z,
            -.0020676f*q.x+.0345105f*q.y+.9994022f*q.z};
    }
    for(int i=0;i<10;i++)for(int j=i+1;j<11;j++)for(int k=j+1;k<12;k++){
        if(simd_distance(points[i],points[j])>1.06f||simd_distance(points[i],points[k])>1.06f||simd_distance(points[k],points[j])>1.06f)continue;
        constexpr int n=7;
        auto unit=[&](int a,int b){
            return 6.61f*simd_normalize(points[i]*float(n-a-b)+points[j]*float(a)+points[k]*float(b));
        };
        auto panel=[&](V3 a,V3 b,V3 c){
            if(simd_dot(a,simd_cross(b-a,c-a))<0)swap(b,c);
            Color white=m.pick({0xf9f9f9,0xfdfdfd,0xfafafa,0xffffff,0xefefef});
            m.tri(a,b,c,white,Ceramic);
        };
        for(int u=0;u<n;u++)for(int v=0;v<n-u;v++){
            panel(unit(u,v),unit(u+1,v),unit(u,v+1));
            if(u+v+2<=n)panel(unit(u+1,v),unit(u+1,v+1),unit(u,v+1));
        }
    }
    Color steel=0x58656b,ice=0xb3bec1,black=0x343d41;
    m.pipe({0,0,-4.63f},{0,0,-3.92f},7.23f,steel,Zinc,8);
    m.pipe({0,0,-3.94f},{0,0,-3.8f},7.27f,ice,Frost,8);
    m.pipe({0,0,-4.73f},{0,0,-4.62f},7.11f,0x888c8e,Zinc,8);
    m.pipe({0,0,-3.87f},{0,0,-3.47f},5.83f,ice,Frost,48);
    m.pipe({0,0,-3.67f},{0,0,-3.58f},5.98f,0x718285,Zinc,48);
    for(int i=0;i<(radius>8.f?5:4);i++){
        float a=i==4?.701f:.5f*PI_F*i-.156f;
        V3 center=m.world({5.53f*sinf(a),-5.53f*cosf(a),0});
        m.basis(center,a,0,radius/6.61f);
        m.pipe({0,0,-12.41f},{0,0,-4.7f},.753f,0x8c9ca1,Zinc,20);
        m.pipe({0,0,-11.88f},{0,0,-10.43f},1.12f,steel,Zinc,10);
        for(float h:{-4.79f,-5.27f,-6.97f,-9.07f,-10.41f}){
            m.pipe({0,0,h-.208f},{0,0,h},.981f,steel,Zinc,16);
            m.pipe({0,0,h},{0,0,h+.094f},1.071f,ice,Zinc,16);
        }
        for(int j=0;j<8;j++){
            float q=PI_F*j*.25f;
            float x=.787f*cosf(q),y=.787f*sinf(q);
            m.pipe({x,y,-10.92f},{x,y,-4.58f},.049f,0x71848c,Zinc,5);
            m.box({x,y,-5.34f},{.15f,.16f,.42f},black);
        }
        if(i==3||i==4){
            for(float x:{-.45f,.45f}){
                m.box({x,-1.12f,-8.42f},{.07f,.081f,8.68f},black);
                m.box({x,-1.48f,-8.42f},{.07f,.081f,8.68f},steel);
            }
            for(int n=0;n<36;n++){
                float h=-4.07f-n*.211f;
                m.box({0,-1.11f,h},{.87f,.061f,.061f},black);
                if(n%4==0)m.box({0,-1.47f,h},{.91f,.056f,.061f},steel);
            }
        }
        m.basis(point,0,0,radius/6.61f);
    }
    for(int j=0;j<8;j++){
        float angle=PI_F*(j+.5f)/4;
        V3 base=m.world({6.667f*sinf(angle),-6.667f*cosf(angle),0});
        m.basis(base,angle,0,radius/6.61f);
        for(int v=-5;v<=5;v++){
            float x=v*.483f;
            m.box({x,0,-4.267f},{.19f,.23f,.63f},v%2?steel:black);
            m.box({x,.071f,-3.67f},{.042f,.052f,.357f},ice);
            m.beam({x,0,-4.534f},{x+.41f,0,-4.074f},.05f,ice);
        }
        for(float h:{-3.51f,-3.7f,-4.1f,-4.57f})m.box({0,0,h},{5.54f,.081f,.056f},h>-4?ice:steel);
        for(int u=0;u<22;u++){
            float x=m.rand(-2.6f,2.6f);
            float h=m.rand(.13f,.72f);
            m.pipe({x,0,-4.71f-h},{x,0,-4.55f},m.rand(.011f,.048f),ice,Frost,4);
        }
        m.basis(point,0,0,radius/6.61f);
    }
    if(start>0.f){
        m.basis(point);
        m.pipe({0,0,-5.04f},{0,0,-4.62f},6.72f,0x34414b,Steel,8);
        m.pipe({0,0,-5.076f},{0,0,-5.037f},6.61f,0x91999c,Frost,8);
        m.pipe({0,0,-4.88f},{0,0,-4.78f},6.93f,0x707f85,Zinc,8);
        m.box({0,4.03f,-7.73f},{3.33f,2.9f,5.58f},0x233037);
        m.pipe({.76f,1.67f,-11.f},{.76f,1.67f,-4.99f},1.64f,0x26303a,Zinc,12);
        for(float z:{-5.51f,-6.37f,-8.41f,-9.91f}) {
            m.pipe({.76f,1.67f,z-.19f},{.76f,1.67f,z},1.83f,black,Zinc,12);
            m.pipe({.76f,1.67f,z},{.76f,1.67f,z+.059f},1.93f,steel,Zinc,12);
        }
        for(int j=0;j<12;j++){
            float a=float(j)*PI_F/6;
            V3 u={sinf(a),-cosf(a),0};
            m.beam(u*2.31f+V3{0,0,-5.69f},u*5.87f+V3{0,0,-4.81f},.231f,black);
        }
        for(float z:{-3.681f,-3.478f}){
            m.pipe({0,0,z},{0,0,z+.091f},5.91f,ice,Frost,48);
        }
        for(int j=0;j<7;j++){
            m.box({0,2.45f,-5.41f-j*.736f},{3.49f,.18f,.083f},j%3?steel:ice);
            for(float x:{-1.46f,.11f,1.46f})m.box({x,2.42f,-5.67f-j*.736f},{.181f,.223f,.68f},steel);
        }
        // Access tower with diagonal railings, grilles and a windward ladder.
        m.basis({-2.81f,-1774.65f,72.12f},-.193f);
        for(float x:{-.536f,.536f})for(float y:{-.55f,.55f})
            m.pipe({x,y,-.69f},{x,y,6.74f},.058f,steel,Zinc,5);
        for(int j=0;j<6;j++){
            float h=j*1.083f;
            for(float y:{-.56f,.56f}){
                m.beam({-.513f,y,h},{.513f,y,h+1.06f},.048f,steel);
                m.beam({-.513f,y,h+1.06f},{.513f,y,h},.042f,black);
            }
            m.box({0,0,h},{1.23f,1.24f,.11f},steel);
            m.box({0,0,h+.066f},{1.27f,1.24f,.031f},ice);
            for(int i=0;i<4;i++)m.box({0,-.592f,h+i*.276f},{.417f,.031f,.032f},ice);
        }
        for(float x:{-.213f,.213f})m.box({x,-.592f,3.14f},{.034f,.032f,6.64f},black);
        m.box({.481f,1.47f,5.81f},{1.21f,3.23f,.129f},black);
        // Small service structures and the safety line along the edge of the pad.
        m.basis({3.94f,-1771.88f,72.f},-.156f);
        m.pipe({0,0,-.76f},{0,0,.134f},7.46f,0xa4aeb2,Frost,12);
        m.pipe({0,0,.134f},{0,0,.16f},7.25f,0x768991,Frost,12);
        for(float s:{-1.f,1.f}){
            for(int j=0;j<=9;j++){
                float y=-.66f-float(j)*.826f;
                m.pipe({s*7.1f,y,-.43f},{s*7.1f,y,.63f},.034f,steel,Zinc,5);
                if(j<9)for(float h:{.31f,.59f})
                    m.beam({s*7.1f,y,h},{s*7.1f,y-.826f,h},.031f,steel);
            }
            m.box({s*4.61f,-6.31f,.37f},{.78f,.58f,.94f},steel);
            m.box({s*4.61f,-6.31f,.881f},{.84f,.64f,.09f},ice);
        }
        m.pipe({-5.72f,-7.23f,-.71f},{-5.72f,-7.23f,2.51f},.046f,black,Steel,6);
        m.beam({-6.1f,-7.23f,2.2f},{-5.34f,-7.23f,2.2f},.052f,steel);
        for(int i=0;i<3;i++){
            float a=float(i)*PI_F*2/3;
            m.beam({-5.72f,-7.23f,1.29f},{-5.72f+.96f*cosf(a),-7.23f+.96f*sinf(a),-.33f},.029f,black);
        }
        m.box({-3.8f,-1.8f,1.14f},{2.5f,2.1f,2.27f},0x6c7c85);
        for(int k=0;k<10;k++){
            float a=-1.38f+.276f*k;
            auto post=[&](float q,float h){
                return V3{8.46f*sinf(q),-9.86f*cosf(q),h-.18f};
            };
            m.beam(post(a,-1.42f),post(a,.42f),.059f,black);
            for(float h:{.22f,.39f})m.beam(post(a,h),post(a+.276f,h),.042f,black);
        }
        m.pipe({-1.83f,-9.67f,-2.f},{-1.83f,-9.67f,1.38f},.361f,steel,Zinc,8);
        m.pipe({-1.83f,-9.67f,1.38f},{-1.83f,-9.67f,1.5f},.406f,ice,Frost,8);
        m.pipe({-1.83f,-9.67f,1.48f},{-1.83f,-9.67f,2.92f},.043f,black,Zinc,6);
        m.beam({-2.27f,-9.67f,2.57f},{-1.39f,-9.67f,2.57f},.047f,steel);
        for(float h:{.3f,.93f,1.64f,2.24f})m.box({-3.8f,-1.8f,h},{2.64f,2.31f,.09f},ice);
    }
    m.finish();
}
void cargoDrones(Builder &m){
    m.begin(16.8f,27.f);
    for(int i=0;i<4;i++){
        m.basis({},.43f+.19f*i,24+i,1.f);
        m.Z*=.824f;
        Color white=0xb1b9bb,dark=0x283336;
        m.box({0,0,0},{2,4.28f,.74f},white);
        m.box({0,-1.68f,.31f},{1.71f,1.28f,.51f},dark,Window);
        m.box({0,0,-1.66f},{2.93f,4.77f,2.12f},0xe0e2dd);
        m.box({0,-2.366f,-1.56f},{2.92f,.112f,2.25f},0xafbbc2);
        m.box({0,0,-2.71f},{3.04f,4.88f,.21f},dark);
        for(float y:{-2.28f,2.28f}){
            for(float x:{-1.21f,1.21f})m.box({x,y,-1.61f},{.167f,.421f,2.37f},dark);
            m.box({0,y,-.511f},{2.83f,.29f,.34f},dark);
            m.box({0,y,-1.54f},{.18f,.24f,1.99f},0x58656b);
        }
        for(float s:{-1.f,1.f}){
            m.beam({s,-1.7f,.36f},{s*2.74f,-1.21f,.09f},.41f,white);
            m.beam({s,1.7f,.36f},{s*2.74f,1.21f,.09f},.41f,white);
            for(int k=-2;k<=2;k++)m.box({s*1.48f,k*.87f,-1.617f},{.18f,.15f,2.16f},0x778183);
            for(float a:{-1.f,1.f}){
                m.beam({s,0,.23f},{s*3.f,a*1.72f,0},.63f,white);
                V3 p={s*3.43f,1.69f*a,0};
                m.pipe(p-V3{0,0,.34f},p+V3{0,0,.27f},1.23f,0x889398,Steel,16);
                m.pipe(p-V3{0,0,.366f},p+V3{0,0,.34f},.977f,dark,Rubber,16);
                m.pipe(p-V3{0,0,.421f},p+V3{0,0,.411f},.442f,white,Steel,12);
                m.pipe(p-V3{0,0,.376f},p+V3{0,0,.351f},.792f,0x67777d,Steel,14);
                m.beam({s*1.46f,a*1.32f,.61f},p+V3{0,0,.31f},.216f,white);
                m.box(p+V3{s*1.16f,0,.014f},{.217f,.37f,.16f},0xc8ddf0,Beacon);
            }
            m.box({s*.81f,-2.29f,-.21f},{.283f,.298f,.32f},0xed9775,Beacon);
        }
        for(int j=-5;j<=5;j++)for(float s:{-1.f,1.f}){
            m.box({s*1.466f,j*.399f,-1.62f},{.047f,.092f,1.82f},0x8b9aa3);
            m.box({j*.237f,s*2.432f,-1.726f},{.073f,.072f,1.53f},0x87949c);
        }
        m.box({0,0,-2.817f},{2.79f,4.59f,.093f},0x8997a2);
        for(int j=0;j<6;j++){
            m.box({.37f,-2.49f,-1.23f-.073f*j},{.51f,.07f,.041f},dark);
            m.box({-1.491f,.27f,-1.26f-.073f*j},{.063f,.832f,.041f},dark);
        }
        for(float y:{-1.87f,1.84f})m.box({0,y,-2.91f},{2.851f,.172f,.184f},0x556168);
        m.light({0,-2.44f,-.37f},{0,0,-1},1.63f,.364f,2);
    }
    m.finish();
}
