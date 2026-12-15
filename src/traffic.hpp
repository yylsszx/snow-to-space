// Cab and bed face along local -X. Units are metres near the listening station.
namespace fleet {
constexpr Color rubber=0x23292b,rim=0x535d62,navy=0x42505a,bone=0x969e9f,gun=0x30393b;
void wheels(Builder& m,float x,float y,float r,bool detail){
    for(float s:{-1.f,1.f}){
        float a=s*y;
        m.pipe({x,a-.46f*r,r},{x,a+.46f*r,r},r,rubber,Rubber,detail?20:8);
        m.pipe({x,a+s*.45f*r,r},{x,a+s*.48f*r,r},.63f*r,rim,Steel,detail?16:7);
        if(!detail)continue;
        m.pipe({x,a+s*.477f*r,r},{x,a+s*.52f*r,r},.518f*r,gun,Steel,12);
        m.pipe({x,a+s*.52f*r,r},{x,a+s*.55f*r,r},.257f*r,rim,Steel,10);
        for(int j=0;j<25;j++){
            float phi=j*2*PI_F/25;
            V3 d={sinf(phi)*r,0,cosf(phi)*r}, side={0,s*r,0};
            m.cuboid(V3{x,a,r}+d,V3{d.z,0,-d.x}*.071f,side*.48f,d*.028f,rubber,Rubber);
            if(j%2)m.box(V3{x,a,r}+d*.416f+side*.54f,V3{.09,.06,.09}*r,bone);
        }
    }
}
void dumper(Builder& m,bool detail,bool longBed=false){
    Color paint=detail?0x52626d:m.pick({0x5e6564,0x63635b,0x776c58,0x4c5559,0x757373,0x566466});
    m.box({.3f,0,2.14f},{14.5f,4.01f,1.61f},gun);
    m.box({-.36f,0,2.94f},{14.9f,5.2f,.64f},rim);
    for(float x:{-5.2f,2.77f,5.76f})wheels(m,x,2.24f,1.48f,detail);
    if(longBed)wheels(m,-2.19f,2.24f,1.48f,detail);
    m.box({-6.04f,0,4.12f},{3.4f,5.16f,2.52f},paint);
    m.box({-6.77f,0,5.59f},{2.03f,4.62f,1.37f},bone);
    m.box({-7.81f,0,5.65f},{.168f,4.21f,.871f},gun,Window);
    m.box({-7.84f,0,3.63f},{.18f,3.36f,1.77f},rubber);
    m.box({-7.59f,0,2.6f},{1.31f,5.88f,.51f},navy);
    m.box({-6.75f,0,6.34f},{2.52f,4.98f,.24f},bone);
    for(float s:{-1.f,1.f}){
        m.box({-6.76f,s*2.34f,5.6f},{1.72f,.17f,.83f},gun,Window);
        m.box({-7.87f,s*2.33f,3.07f},{.24f,.81f,.254f},0xe5d9c4,Headlight);
        m.box({-4.36f,s*2.32f,3.55f},{2.72f,.74f,.83f},navy);
        if(detail){
            m.box({-5.43f,s*2.58f,4.84f},{.42f,.37f,2.6f},rim);
            m.box({-6.73f,s*2.59f,4.52f},{1.56f,.34f,1.06f},rim);
            m.beam({-7.63f,s*2.27f,6.39f},{-7.83f,s*2.96f,6.03f},.102f,gun);
            m.box({-7.92f,s*2.96f,5.65f},{.27f,.16f,.76f},rim);
            for(int j=0;j<7;j++)m.box({-7.79f,s*2.68f,1.62f+j*.33f},{.75f,.19f,.106f},bone);
            m.pipe({-4.36f,s*2.01f,4.1f},{-4.36f,s*2.01f,6.89f},.18f,gun);
        }
    }
    if(detail){
        for(int j=0;j<10;j++)m.box({-7.98f,0,3.16f+j*.128f},{.15f,3.5f,.06f},rim);
        for(int j=-2;j<3;j++)m.box({-7.96f,j*.87f,5.67f},{.17f,.12f,.9f},bone);
    }
    // An open, tapered steel hopper with pressed reinforcing ribs.
    m.box({1.51f,0,3.48f},{12.69f,5.64f,.57f},gun);
    m.box({-4.69f,0,5.31f},{.46f,5.95f,3.9f},paint);
    m.box({-5.52f,0,7.14f},{2.53f,6.02f,.23f},paint);
    m.beam({7.88f,0,3.67f},{6.82f,0,6.94f},5.78f,paint,Steel,.37f);
    for(float s:{-1.f,1.f}){
        float y=2.85f*s;
        m.face({-4.91f,y,3.44f},{8.04f,y,3.44f},{6.97f,y,7.08f},{-4.91f,y,7.08f},paint,Paint);
        m.box({1.57f,y,3.78f},{12.99f,.39f,.44f},rim);
        m.box({1.09f,y,7.03f},{12.37f,.37f,.231f},bone);
        for(int j=0;j<9;j++){
            float x=-4.08f+j*1.314f;
            if(detail)m.box({x,y+s*.035f,5.41f},{.766f,.19f,2.48f},0x34414a);
            m.beam({x-.54f,y+s*.141f,4.12f},{x-.77f,y+s*.141f,6.95f},.19f,paint);
        }
        m.beam({8,y,3.65f},{6.96f,y,7.08f},.44f,rim);
        m.box({7.79f,y,3.51f},{.37f,.43f,.24f},0xa33a26,Beacon);
    }
}
void rover(Builder &m,bool detail){
    Color paint=m.pick({0xa7a69e,0xcccbc1,0x979d9c,0x858a8c});
    m.box({0,0,.79f},{4.93f,2.06f,.69f},gun);
    wheels(m,-1.64f,.915f,.544f,detail);
    wheels(m,1.57f,.915f,.544f,detail);
    m.box({0,0,1.212f},{4.97f,2.21f,.48f},paint);
    m.box({.56f,0,1.63f},{3.8f,2.16f,.94f},paint);
    m.box({.51f,0,1.69f},{3.89f,2.19f,.586f},gun,Window);
    m.box({.56f,0,2.109f},{3.86f,2.28f,.171f},paint);
    m.box({-2.5f,0,.92f},{.21f,2.32f,.24f},rubber);
    m.box({-2.48f,0,1.21f},{.12f,1.38f,.35f},navy);
    for(float s:{-1.f,1.f}){
        m.box({-2.52f,s*.876f,1.25f},{.15f,.32f,.27f},0xebe1c7,Headlight);
        for(int i=0;i<4;i++)m.box({-.1f+i*1.17f-1.19f,s*1.098f,1.76f},{.161f,.13f,.84f},paint);
        m.box({.57f,s*.784f,2.23f},{3.72f,.085f,.13f},navy);
        if(detail){
            m.box({-1.37f,s*1.22f,1.56f},{.27f,.16f,.26f},rim);
            m.box({.03f,s*1.13f,.79f},{2.44f,.26f,.183f},bone);
        }
    }
    m.pipe({2.39f,0,1.36f},{2.74f,0,1.36f},.533f,rubber,Rubber);
    m.box({-.72f,0,2.27f},{.42f,1.61f,.168f},rim);
}
void attendant(Builder& m,float lean){
    auto coat=m.pick({0x252d31,0x46443f,0x393b38,0x313639});
    m.box({0,0,1.1f},{.376f,.51f,.584f},coat);
    m.pipe({0,0,1.32f},{-.04f,0,1.54f},.208f,coat);
    m.pipe({0,0,1.5f},{-.043f,0,1.81f},.172f,gun);
    m.pipe({-.022f,0,1.72f},{-.033f,0,1.838f},.181f,coat);
    for(float s:{-1.f,1.f}){
        V3 knee={s*lean*.73f-.046f,s*.126f,.46f},boot={s*lean,s*.162f,.108f};
        m.beam(boot,knee,.158f,gun);
        m.beam(knee,{0,s*.119f,.92f},.204f,coat);
        m.box(boot-V3{.04f,0,.025f},{.28f,.16f,.14f},rubber);
        m.beam({0,s*.252f,1.334f},{-s*lean,s*.308f,1.048f},.161f,coat);
        m.beam({-s*lean,s*.308f,1.048f},{-.09f-s*lean,s*.306f,.764f},.121f,coat);
    }
}
}
void haulRoads(Builder& m){
    m.begin(17,35);
    auto seed=m.rng;
    constexpr float scale[]={.477f,.422f,.39f,.355f,.379f,.398f,.326f,.267f};
    constexpr float cadence[]={43.f,47.f,39.f,38.f,37.f,41.f,35.f,34.f};
    constexpr float center[][2]={{59.1f,12.61f},{46.9f,6.31f},{6.81f,-18.3f},
        {-23.6f,-44.1f},{119.32f,10.12f},{57.4f,-49.f},{162.71f,-95.14f},{5.2f,45.3f}};
    for(int lane=0;lane<8;lane++){
        Haul a=roads[lane];
        for(int way=0;way<2;way++){
            float s=scale[lane],sign=way?1.f:-1.f;
            float offset=sign*a.width*.433f;
            float spacing=cadence[lane];
            if(lane==4)continue;
            int count=lane<2?3:lane<4?5:8;
            for(int j=-count;j<=count;j++){
                float base=center[lane][way]+j*spacing;
                if(j)base+=m.rand(-.137,.137)*spacing;
                if(lane>=5 && j!=0){
                    float stagger=way?-.177f:.213f;
                    base+=(stagger+.137f*sinf(j*7.65f+lane))*spacing;
                    if(way==0 && j==-2 && lane==6)continue;
                    if(way==1 && j==3 && lane==5)continue;
                }
                for(int type=0;type<2;type++){
                    if(type==1&&m.rnd()<.17f)continue;
                    if(j!=0 && m.rnd()<(type?.16f:.13f))continue;
                    float x=base+type*sign*spacing*m.rand(.293f,.396f);
                    if(x>245||x< -182)continue;
                    if(lane==2&&x>49&&x<109)continue;
                    if(lane==4&&x< -39.f)continue;
                    float angle=atanf(a.incline)+(way?PI_F:0);
                    V3 pos={x,roadY(a,x)-offset,.031f+roadZ(a,x)};
                    if(lane>=6){
                        float arc=x/a.r;
                        pos={(a.r+offset)*sinf(arc),-(a.r+offset)*cosf(arc),a.h+.02f};
                        angle+=arc;
                    }
                    m.basis(pos,angle,8+lane+8*way,s*(type?1.1f:.82f));
                    m.X.z=m.X.x*a.grade;
                    m.Y.z=m.Y.x*a.grade;
                    if(type==1)fleet::rover(m,false);
                    else{
                        m.X*=1.35f;
                        fleet::dumper(m,false,true);
                    }
                    float flux=m.rand(.31f,1);
                    if(type==0){
                        // Covers secured with two long rails and tie-downs.
                        if((lane+j+way)%3==0 || (lane==0&&way==0)){
                            m.box({1.14f,0,6.99f},{11.67f,5.71f,.24f},0x51574c);
                            for(float side:{-1.f,1.f}){
                                m.box({1.14f,side*2.73f,7.09f},{12.45f,.11f,.16f},0x909893);
                                m.beam({-4.71f,side*2.83f,6.82f},{6.44f,side*2.83f,6.91f},.267f,0x858b86);
                                for(int k=0;k<4;k++)
                                    m.box({k*2.67f-3.01f,side*2.99f,5.47f},{1.77f,.12f,2.29f},0x42483d);
                            }
                        }
                        flux*=lane==0?1.43f:1.01f;
                    }
                    m.light({type?-2.61f:-8.13f,0,type?1.25f:3.19f},{-1,0,-.226f},type?10:12,flux);
                    auto saved=m.rng;
                    m.light({type?2.34f:6.43f,0,type?1.04f:1.36f},{1,0,.08f},
                            type?13.7f:18.61f,flux*(type?.96f:1.34f),4);
                    m.rng=saved;
                }
            }
        }
    }
    // Broken line of hauling trucks across the curved southern shelf.
    for(float x:{-4.6f,10.1f,36.71f,64.14f,103.6f,118.5f,168.3f,182.64f,201.1f}){
        bool east=x==10.1f||x==36.71f||x==118.5f||x==182.64f;
        float side=east?-1.f:1.f;
        float y=roadY(roads[4],x)+side*2.89f;
        m.basis({x,y,roadZ(roads[4],x)+.03f},atanf(roads[4].incline)+(east?PI_F:0),east?20:12,.328f);
        m.X*=1.33f;
        m.X.z=m.X.x*roads[4].grade;
        fleet::dumper(m,false,true);
        m.light({-8.13f,0,3.19f},{-1,0,-.196f},13,m.rand(.41f,1.41f));
        m.light({6.43f,0,1.36f},{1,0,.08f},18.8f,m.rand(.57f,1.14f),4);
    }
    for(int j=0;j<2;j++){
        m.basis({0,0,0},0,6+j,.361f);
        m.X*=1.27f;
        m.X.z=m.X.x*.019f;
        fleet::dumper(m,false,true);
        m.light({-8.13f,0,3.19f},{-1,0,-.176f},17,1.97f);
        m.light({6.43f,0,1.36f},{1,0,.08f},16.7f,1.13f,4);
    }
    // The middle circular access lane shares the rotation of the inner pair.
    for(int way=0;way<2;way++)for(int j=-9;j<=9;j++){
        float offset=way?2.3f:-2.3f;
        float r=1068.f+offset;
        float a=(j*29.7f+way*12.f+m.rand(-6.f,6.f))/r;
        m.basis({r*sinf(a),-r*cosf(a),27.f},a+(way?PI_F:0),15+8*way,.289f);
        if(j%3){
            m.X*=1.37f;
            fleet::dumper(m,false,true);
            m.light({-8.13f,0,3.19f},{-1,0,-.226f},12,.61f);
            m.light({6.43f,0,1.36f},{1,0,.08f},16.81f,.88f,4);
        }else fleet::rover(m,false);
    }
    // The summit, station and opening models retain their own random stream.
    m.rng=seed;
    m.rng.discard(1494);
    m.finish();
}
