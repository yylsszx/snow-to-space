// Paired mobile digging gantries. Dimensions use the same datum as the liner.
namespace yard {
constexpr Color steel=0x515e64, light=0x98a1a3, dark=0x222b2f, rail=0x81817a, brown=0x8c775c;
Color plate(Builder &m){return m.pick({0x354248,0x566066,0x475257,0x586365,0x707474,0x30393d});}
void crawler(Builder& m,V3 p,float w){
    for(float side:{-1.f,1.f}){
        V3 q=p+V3{0,side*6,0};
        m.box(q+V3{0,0,4},{w,5.5f,7.4f},dark,Rubber);
        m.box(q+V3{0,side*2.77f,4},{w-2,.57f,4.5f},steel);
        for(int i=0;i<7;i++){
            float x=(w-5)*(i/6.f-.5f);
            m.pipe(q+V3{x,side*2.7f,4},q+V3{x,side*3.23f,4},1.71f,plate(m),Steel,10);
            m.pipe(q+V3{x,side*3.2f,4},q+V3{x,side*3.37f,4},.79f,dark,Steel,8);
        }
        for(float x=-.5f*w;x<.5f*w;x+=1.18f){
            m.box(q+V3{x,0,7.7f},{.8f,6.1f,.48f},plate(m));
            m.box(q+V3{x,0,.34f},{.8f,6.1f,.61f},steel);
        }
    }
    m.box(p+V3{0,0,8.6f},{w-5,13.2f,6.3f},steel);
    m.box(p+V3{0,0,11.4f},{w-8,15.2f,2.1f},rail);
    m.pipe(p+V3{0,0,12},p+V3{0,0,15},6.2f,dark,Steel,12);
}
void arm(Builder& m,V3 p,float scale){
    m.basis(p,0,0,scale);
    m.Z*=.841f;
    crawler(m,V3{134,0,0},36);
    m.box({134,0,17},{22,17,6},steel);
    for(float s:{-1.f,1.f}){
        for(float h:{20.f,27.f})m.box({75,7*s,h},{173,1.03f,1.08f},steel);
        for(int j=0;j<22;j++){
            float x=-10+j*7.75f;
            m.beam({x,s*7,j%2?20.f:27.f},{x+7.75f,s*7,j%2?27.f:20.f},.73f,plate(m));
            m.box({x,s*7,23.5f},{.32f,.32f,7},light);
            m.box({x,0,27},{.42f,14,.44f},plate(m));
        }
        m.box({78,s*4,20.5f},{167,1.3f,1.46f},rail);
        m.beam({126,s*6,21},{133,s*6,14},2,steel);
        m.box({143,s*5,31},{1.3f,1.4f,10},dark);
        m.beam({143,s*5,36},{138,s*5,40},1,rail);
        m.beam({139,s*5,39},{141,s*5,27},.57f,steel);
    }
    m.box({138,0,40},{3,16,1.4f},steel);
    // Returns of the belt wrap around a drum at the head of the truss.
    m.pipe({154,-7.8f,22},{154,7.8f,22},2.37f,steel,Steel,14);
    for(float s:{-1.f,1.f}){
        m.beam({152,s*7.1f,27},{162,s*7.1f,19},.91f,dark);
        m.beam({7,s*7.4f,20},{156,s*7.4f,20},.76f,0x323c42);
        m.beam({132,s*6,26},{132,s*6,39},1.11f,dark);
        m.beam({132,s*6,40},{139,s*6,39},.91f,dark);
        m.beam({146,s*6,28},{136,s*6,41},.66f,steel);
        m.beam({151,s*4,21},{160,s*4,20},.61f,0x858a89);
    }
    for(float y:{-6.77f,6.77f})m.box({89,y,30.76f},{140,.52f,.59f},light);
    for(float x:{136.f,141.5f}){
        m.beam({x-3.5f,-8.5f,44.3f},{x,-2.6f,40.1f},.61f,rail);
        m.beam({x-3.5f,.71f,44.3f},{x,4.1f,40.1f},.76f,steel);
        m.box({x-3.5f,-3.7f,44.3f},{.81f,11.2f,.72f},steel);
    }
    for(float y:{-7.f,-2.f,2.f,7.f})m.beam({143.f,y,36.f},{137.f,y,24.f},.78f,steel);
    for(int j=0;j<19;j++){
        float x=4.61f+8.18f*j;
        m.box({x,0,28.21f},{7.62f,5.56f,.46f},rail);
        m.box({x,0,28.64f},{7.79f,3.93f,.56f},dark);
        m.box({x,6.77f,29.1f},{.51f,.51f,3.77f},steel);
        m.box({x,-6.77f,29.1f},{.51f,.51f,3.77f},steel);
        m.beam({x,3.1f,27.f},{x,-3.1f,28.6f},.38f,light);
    }
    m.beam({-7,0,18},{12,0,21},8.5f,steel,Steel,8.71f);
    m.box({143,0,36},{2,11,1},rail);
    for(int j=0;j<18;j++){
        float x=j*8+9;
        m.beam({x,-6,20},{x+8,6,20},.54,steel);
        m.beam({x,-6,20},{x+8,-6,24},.43,dark);
    }
}
// Front and rear legs are raked independently. Stanchions, running ropes
// and warning lights all use the same surveyed support frame.
V3 support(bool small,float s,float x,float y,float z){
    struct S {float root,crown,mid,taper,width,top,tie,shift,tilt;};
    constexpr S legs[2][2]={
        {{-20.739,-10.336,.253,.230,.687,114.292,40.26,.172,.049},
         {4.033,32.141,-2.787,.176,.793,112.293,37.965,3.191,.051}},
        {{-15.446,-18.296,-1.126,-.291,.784,116.127,41.043,-2.317,-.214},
         {9.464,34.328,-10.002,-.116,.844,117.549,42.158,-.188,-.055}}
    };
    S a=legs[small][s>0];
    float u=(z-39.f)/81.f;
    if(small)x*=s<0?.769f:.842f;
    V3 q={lerp(a.root,a.crown,u)+.88f*x+y*a.taper,a.mid+u*a.shift+a.width*y,
            lerp(a.tie,a.top,u)+a.tilt*y};
    if(!small)return q;
    q.x+=s*2.9f*smooth(46.f,89.f,z);
    if(s<0)q.x-=.63f;
    // Transform the survey of the inner tower into its independently
    // measured deck frame. Cable ends stay attached to the new deck.
    return V3{-2.95137f,8.78554f,.02573f}+V3{1.016921f,.096146f,-.055502f}*q.x+
        V3{-.156425f,.741454f,-.000648f}*q.y+V3{.033779f,.033106f,1.027511f}*q.z;
}
void tower(Builder& m,float s,bool small){
    auto pt=[&](float x,float y,float z){return support(small,s,x,y,z);};
    for(float u:{-1.f,1.f})for(float v:{-1.f,1.f}){
        float x=u*4.6f, y=v*17.3f;
        m.beam(pt(x,y,24),pt(x,y,118),1.31f,plate(m),Steel,1.44f);
        m.beam(pt(x,y+v*1.4f,43),pt(x,y+v*1.4f,119),.43f,light);
        m.beam(pt(x,y-v*1.75f,46),pt(x,y-v*1.75f,108),.53f,dark);
        m.beam(pt(x,y,34),pt(x+u*5,y+v*4.1f,20),3.4f,steel);
        m.pipe(pt(x,y,42),pt(x,y,106),.54f,rail,Zinc);
    }
    for(int i=0;i<8;i++){
        float z=37+i*9.2f;
        Color floor=plate(m);
        if(i%3==0)m.beam(pt(0,-19,z),pt(0,19,z),8.73f,floor,Steel,.42f);
        else m.beam(pt(-4.1f*s,-17,z),pt(-4.1f*s,17,z),1.06f,dark,Steel,.41f);
        for(float a:{-1.f,1.f}){
            float y=a*17.3f;
            m.beam(pt(-4.6f,y,z),pt(4.6f,y,z+9.2f),.53f,light);
            m.beam(pt(4.6f,y,z),pt(-4.6f,y,z+9.2f),.66f,dark);
            m.beam(pt(4.6f*s,y,z),pt(4.6f*s,0,z+9.2f),.58f,plate(m));
            if(i%3==1)m.beam(pt(4.6f*s,y,z+9.2f),pt(4.6f*s,0,z),.46f,steel);
            m.box(pt(0,y,z+1.f),{10.16f,1.74f,.83f},steel);
            if(i%2==1){
                m.box(pt(0,y+a*1.2f,z+.17f),{11.7f,2.6f,.37f},steel);
                m.box(pt(0,y+a*2.77f,z+1.5f),{14.3f,.17f,.16f},brown);
                for(int k=-3;k<=3;k++)m.box(pt(2.33f*k,y+a*2.77f,z+.75f),{.18f,.18f,1.51f},light);
            }
        }
        m.beam(pt(4.6f*s,0,z),pt(4.6f*s,0,z+9.2f),1.13f,steel);
        if(i==2||i==4||i==6){
            for(int k=0;k<2;k++)m.beam(pt(4.58f*s,-17,z+1.87f*k),pt(4.58f*s,17,z+1.87f*k),.52f,rail);
            for(int k=0;k<15;k++)
                m.beam(pt(4.61f*s,-17+2.25f*k,z),pt(4.61f*s,-14.75f+2.25f*k,z+1.87f),.24f,steel);
        }
        for(int b=0;b<2;b++)m.box(pt(m.rand(-4,4),m.rand(-16,16),z+2.5f),{1.21f,1.81f,m.rand(1.1f,4.41f)},plate(m));
        if(i%2)m.beam(pt(0,-17,z+1),pt(0,17,z+10.2f),.39f,steel,Steel,.73f);
    }
    for(float side:{-1.f,1.f}){
        m.box(pt(0,side*16,113),{6,3.98f,11},dark);
        for(int k=0;k<5;k++)
            m.beam(pt((k-2)*1.86f,side*18.9f,108),pt((k-2)*1.86f,side*18.9f,119),.47f,k%2?rail:light);
        m.beam(pt(s*4.f,side*15.f,116),pt(s*9.f,side*14.f,108),3.16f,steel);
        m.pipe(pt(s*8.72f,side*12.f,108),pt(s*8.72f,side*17.f,108),2.04f,dark);
        for(float dz:{0.f,2.3f,4.6f}){
            m.box(pt(3*s,side*18.72f,dz+32),{1.63f,1.31f,1.07f},dark);
            m.box(pt(2.74f*s,side*19.68f,dz+32),{.38f,.32f,.31f},0xff958e,Beacon);
        }
        for(float z:{38.f,71.f}){
            m.light(pt(4.83f*s,side*19.21f,z),{.47f*s,side*.17f,-1},14.18f,z<39.f?1.84f:.23f,3);
        }
        m.light(pt(2.71f*s,side*19.7f,34),{0,0,-1},2.87f,.57f,2);
        m.box(pt(5.13f*s,side*19,38),{.53f,.61f,.31f},0xd1e1e3,Headlight);
        // Narrow suspended cable trays, ladders and the upper bridge.
        for(int j=0;j<3;j++){
            float dx=float(j-1)*1.7f;
            m.beam(pt(dx,side*19.27f,36.42f),pt(dx,side*19.27f,107.65f),j==1?.19f:.29f,j==0?light:steel);
        }
        for(int j=0;j<71;j++){
            float z=36.45f+float(j);
            m.beam(pt(-1.68f,side*19.18f,z),pt(0,side*19.18f,z),.18f,j%4?steel:light);
        }
        for(int j=0;j<(small?2:1);j++){
            float offset=float(j)*3.63f;
            m.box(pt(offset-4,side*15.44f,121.5f+float(j)),{2.4f,3.3f,small?3.16f+float(j):1.2f},j==1?steel:rail);
        }
        if(small)m.pipe(pt(-3,side*16.f,121),pt(-3,side*16.f,126),.22f,steel,Steel,6);
        m.beam(pt(5.43f*s,side*17.11f,40),pt(5.43f*s,side*17.11f,117),.76f,light);
        // The working lamps face away from both cable housings.
        V3 contact=pt(s*8.81f,side*15.61f,107.9f);
        m.beam(pt(s*5.41f,side*14.81f,116.87f),contact,3.56f,0x869094,Steel,2.79f);
        for(float dy:{-1.f,1.f})m.box(contact+V3{2.14f*s,dy*.76f,0},{.32f,.46f,.35f},0xffb8b3,Beacon);
        m.box(pt(s*6.63f,side*16.f,78.26f),{2.1f,1.55f,1.45f},dark);
        m.box(pt(s*7.89f,side*16.f,78.26f),{.36f,.67f,.24f},0xe4e4d9,Headlight);
        auto state=m.rng;
        m.light(pt(s*8.41f,side*16.3f,78.06f),{.47f*s,.06f*side,-1},29.64f,side<0?1.81f:1.43f,3);
        m.light(contact+V3{2.16f*s,0,0},{.68f*s,0,-1},3.18f,.63f,2);
        m.rng=state;
        for(int k=0;k<4;k++){
            float gap=k*.94f;
            V3 a=pt(7*s,side*(14+gap),109);
            V3 b=s>0?V3{89.4f+2.4f*side,side*(11.49f+gap),49.2f+1.3f*side}:V3{-104,side*(10+gap),51};
            m.beam(a,b,.187f,k==3?light:0x52636b,k==2?Zinc:Steel);
            V3 q=a*.47f+b*.53f;
            if(k==2){
                m.beam(q-(b-a)*.047f,q+(b-a)*.047f,1.67f,plate(m),Steel,2.23f);
                for(float r:{-.036f,-.021f,.021f,.036f})m.beam(q+(b-a)*(r-.002f),q+(b-a)*(r+.002f),1.91f,dark,Steel,2.51f);
            }
        }
        if(s>0){
            for(int k=0;k<2;k++){
                V3 a=pt(7*s,side*(14.94f+.65f*k),110);
                V3 b={89+2.f*side,side*(11.31f+.61f*k),50.1f+1.3f*side};
                m.beam(a,b,.196f,k%2?steel:light);
            }
        }
        V3 stop=s>0?V3{89.4f+2.4f*side,side*13.f,49.2f+1.3f*side}:V3{-103,side*12,50};
        m.box(stop,{6,5,3},steel);
        if(s>0)m.beam(stop,{96.1f+1.65f*side,-7.87f+side*13.13f,53.4f+1.17f*side},1.84f,dark,Steel,2.13f);
        m.beam(stop,V3{stop.x-4*s,side*12,30},2.26f,steel,Steel,4.2f);
        m.beam(stop,V3{stop.x+6*s,side*12,31},1.7f,dark,Steel,1.5f);
    }
    // Tension ropes over the crown sheaves. The two towers splay under load.
    V3 cornerL=pt(0,-20.f,120),cornerR=pt(0,20.f,120);
    m.beam(cornerL,cornerR,small?8.24f:9.2f,plate(m),Steel,1.19f);
    if(small){
        // A double thickness diagonal web on the engine side.
        for(float sign:{-1.f,1.f}){
            m.beam(pt(sign*3.9f,-17,40),pt(sign*3.9f,-17,111),1.43f,steel);
            m.beam(pt(sign*4,7.1f,110),pt(sign*4,7.1f,39),1.43f,dark);
            for(float delta:{-1.f,1.f})m.beam(pt(sign*4,delta*7.91f,110),pt(sign*4,delta*7.91f,39),1.26f,steel);
            m.beam(pt(sign*3.11f,0,41),pt(sign*3.11f,0,116),2.63f,0x414e55);
            for(int i=0;i<6;i++){
                float h=41.f+i*11.37f;
                if(s>0)m.beam(pt(sign*4.63f,sign*15,h),pt(sign*4.63f,0,h+10.8f),.61f,0x3c4d55,Steel,1.21f);
                if(s>0)m.beam(pt(sign*4.63f,-sign*15,h),pt(sign*4.63f,0,h+10.8f),.81f,0x364247,Steel,1.31f);
                m.beam(pt(sign*4.63f,-15,h),pt(sign*4.63f,15,h),.91f,rail);
                m.box(pt(-2.6f*sign,2.7f*sign,h+2.84f),{3.3f,4.3f,6.47f},steel);
                if(i%2==0)m.box(pt(-4.81f,sign*18.f,h+1.34f),{2.71f,2.73f,1.93f},0x343a3c);
            }
            for(int j=0;j<5;j++){
                float y=sign*(12.1f+j*.95f);
                if(s<0)m.beam(pt(1.f,y,114.f),support(true,-s,0,y,116.7f),.164f,0x435155);
            }
        }
    }else{
        for(int j=0;j<10;j++){
            float v=-18.16f+j*4.06f;
            m.beam(pt(0,v,120.83f),pt(0,v+3.92f,120.83f),8.71f,j%4==0?0x9aa4a9:j%3==0?0x49565d:0x2c383d,Steel,.32f);
            if(j%3==1)m.beam(pt(.81f,v+.31f,121.06f),pt(.81f,v+2.61f,121.06f),4.69f,0x889095,Steel,.13f);
        }
        for(float sign:{-1.f,1.f}){
            m.beam(pt(2.91f*sign,0,119.7f),pt(2.91f*sign,0,39.86f),2.33f,0x2a353b,Steel,2.1f);
            m.beam(pt(4.7f,sign*16.9f,107),pt(4.7f,sign*16.9f,40),1.74f,0x424d51,Steel,1.27f);
            for(int j=0;j<14;j++){
                float h=41.4f+4.79f*j;
                m.beam(pt(-3.7f*sign,17.f*sign,h),pt(-3.7f*sign,5.f*sign,h),.45f,rail,Steel,.34f);
                if(j%2==0)m.beam(pt(-3.7f*sign,17.f*sign,h+3.21f),pt(-3.7f*sign,0,h),.64f,steel);
                m.beam(pt(3.16f*s,0,h),pt(3.16f*s,sign*(j%2?14.f:9.f),h+2.76f),.57f,0x354349);
            }
            for(int j=0;j<4;j++){
                float h=42.1f+16.77f*j;
                m.beam(pt(3.f,sign*14.7f,h),pt(3.f,sign*1.1f,h),2.83f,0x3b464a,Steel,.97f);
                m.beam(pt(3.f,sign*14.7f,h+1.8f),pt(3.f,sign*1.1f,h+1.8f),.18f,rail);
                for(int k=1;k<6;k++)m.beam(pt(3.1f,sign*2.41f*k,h),pt(3.1f,sign*2.41f*k,h+1.93f),.16f,light);
            }
        }
        if(s<0){
            for(float z:{111.1f,103.8f,86.3f,80.2f}){
                for(float sign:{-1.f,1.f})for(int j=0;j<3;j++){
                    float y=sign*(10.41f+1.36f*j);
                    m.beam(pt(.29f,y,z),support(false,1,-.84f,y,z+1.23f),.151f,j==1?steel:light,Zinc);
                }
            }
            for(float h:{104.f,115.f})m.box(pt(-4.86f,-18.67f,h),{.37f,.56f,.57f},0xffaa9f,Beacon);
        }
    }
    if(!small){
        for(float sign:{-1.f,1.f}){
            float y=sign*16.91f;
            // Front fascia of the tower head, with recessed sheaves.
            m.beam(pt(5.26f*s,y,108.1f),pt(7.1f*s,y,88.62f),1.51f,0x3a464d,Steel,1.21f);
            m.beam(pt(6.19f*s,y,103.7f),pt(7.14f*s,y,106.84f),2.31f,light,Steel,.71f);
            m.beam(pt(5.91f*s,y,103.71f),pt(9.74f*s,y,104.67f),1.19f,0x8e989f);
            m.beam(pt(9.61f*s,y,104.67f),pt(5.11f*s,y,83.91f),2.26f,0x475461,Steel,1.51f);
            m.beam(pt(5.3f*s,0,119.f),pt(5.3f*s,sign*7.2f,108.26f),1.37f,0x263139);
            m.beam(pt(5.61f*s,0,109.42f),pt(5.61f*s,sign*10,87.f),1.21f,dark,Steel,1.51f);
            for(int j=0;j<5;j++){
                float yy=sign*(4.7f+j*2.46f);
                m.beam(pt(5.36f*s,yy,120.43f),pt(5.36f*s,yy,107.61f),.97f,j%2?0x364249:0x445158);
            }
        }
        for(float y:{-6.8f,6.8f})m.beam(pt(6.39f*s,y,119.8f),pt(6.39f*s,y,106.8f),3.7f,0x27363b,Steel,1.73f);
        for(int j=0;j<19;j++){
            float v=-17.4f+1.9f*j;
            m.box(pt(1.2f,v,120.92f),{8.36f,1.54f,.27f},j%8<2?0x6b767c:j%8==6?0x889299:0x3a4448);
        }
    }
    for(int k=-3;k<=3;k++){
        float y=k*3.96f;
        m.beam(pt(5.61f*s,y,108.3f),pt(5.61f*s,y,119.87f),.63f,k%2?steel:light,Zinc,1.21f);
        m.box(pt(5*s,y,107.9),{1.44f,2.84f,.54f},steel);
        m.beam(pt(5.27f*s,y,107.89f),pt(5.27f*s,y,119.17f),.32f,0x344046,Steel,1.63f);
        m.pipe(pt(s*6.4f,y,110.91f),pt(s*6.4f,y,118.25f),.36f,k%3?dark:light,Steel,6);
    }
    for(int k=0;k<6;k++){
        float y=14.f+.56f*k;
        V3 a=pt(s*3,y,121.77f), b=pt(s*3,-y,121.77f);
        m.beam(a,b,.22f,k%2?light:steel);
        if(s>0)m.beam(pt(7.f*s,-y,108),{87.f,-11.33f-.54f*k,49.f},.211f,k%2?light:steel);
    }
    for(int j=-2;j<=2;j++){
        float y=j*5.8f;
        m.box(pt(0,y,115),{7.4f,1.14f,9.81f},plate(m));
        m.pipe(pt(-5,y,116),pt(5,y,116),1.86f,steel,Steel,12);
        if(!small&&j%2)m.pipe(pt(-.72f,y,107),pt(-.72f,y,119.6f),1.85f,0x212b31,Steel,10);
    }
    if(!small&&s<0){
        for(float side:{-1.f,1.f}){
            V3 a=side>0?V3{-14.68,11.1,115.86}:V3{-15.52,-8.12,115.69};
            V3 b=support(false,1,1.41f,side*12.16f,118.46f);
            for(V3 c:{a,b}){
                // Twin flanges, winding drum, axle and cheek plates.
                m.pipe(c-V3{0,1.91,0},c+V3{0,1.91,0},2.35f,steel,Steel,16);
                for(float j:{-1.f,1.f}){
                    m.pipe(c+V3{0,1.71f*j,0},c+V3{0,2.13f*j,0},2.79f,light,Steel,16);
                    m.pipe(c+V3{0,2.13f*j,0},c+V3{0,2.37f*j,0},1.93f,dark,Steel,12);
                    m.pipe(c+V3{0,2.37f*j,0},c+V3{0,2.74f*j,0},.68f,light);
                    m.beam(c+V3{0,2*j,0},c+V3{1.4f,2*j,-4.72f},1.21f,steel);
                }
            }
            for(int j=0;j<4;j++)for(float h:{-2.28f,2.28f}){
                V3 off={0,.93f*(j-1.5f),h};
                m.beam(a+off,b+off,.29f,j%2?0x99acb7:0x747f88,Zinc);
            }
        }
        // Rear cable bed, the stack and its cradles.
        V3 drive={-16.33f,5.73f,111.43f};
        for(float b:{-1.f,1.f}){
            V3 foot=pt(-2.6f,b*13.71f,108.77f);
            V3 hub={-15.14f,b*10.1f+.93f,113.12f};
            m.beam(hub,foot,2.51f,steel,Steel,2.6f);
            m.beam(hub,pt(-2.1f,b*13.71f,117),1.44f,rail);
            m.beam(hub+V3{-.31f,0,-.92f},pt(1.61f,b*13.71f,100.48f),1.23f,steel);
            m.beam(hub,drive,1.73f,steel,Steel,2.8f);
            m.beam(pt(4,b*18,119.f),pt(-6,b*18,119.f),.361f,rail);
            for(int j=0;j<3;j++)m.pipe(hub+V3{-1.f+float(j),0,-2},foot+V3{-1.f+float(j),0,-7},.28f,rail,Steel,6);
        }
        m.box(drive,{5.f,5.91f,2.11f},steel);
        m.beam(drive,pt(-1,5.73f,111.f),3.51f,dark);
        m.pipe({-16.33,5.73,109},{-16.33,5.73,118.79},1.61f,steel,Steel,12);
        m.pipe({-16.33,5.73,118.79},{-16.33,5.73,119.31},1.85f,light,Steel,12);
    }
}
void deck(Builder& m,bool small){
    float rear=small?-131.2f:-119.4f;
    m.box({(rear+91)*.5f,0,29.4f},{91-rear,28,13},dark);
    m.box({(rear+90)*.5f,0,36.65f},{90-rear,32,2.2f},steel);
    for(float s:{-1.f,1.f}){
        m.box({(rear+90)*.5f,s*15.f,22.4f},{90-rear,2,2.44f},light);
        m.box({(rear+90)*.5f,s*15.5f,35.6f},{90-rear,1.6f,2.5f},light);
        m.box({(rear+90)*.5f,s*16.f,32.65f},{90-rear,.87f,1.5f},rail);
        m.box({(rear+90)*.5f,s*14.7f,39.5f},{90-rear,.36f,.36f},light);
        int sections=small?24:22;
        for(int sidx=0;sidx<sections;sidx++){
            float x=lerp(rear,86.f,float(sidx)/sections);
            m.box({x,s*15.1f,30.5f},{1.23f,1.4f,17.8f},plate(m));
            m.beam({x,s*15,23},{x+8.6f,s*15,34.4f},1.3f,plate(m));
            m.box({x+4.4f,s*10,38},{8.1f,8.7f,.69f},plate(m));
            m.box({x+3.7f,s*15.f,38.5f},{.29f,.27f,2.2f},rail);
            for(int j=0;j<5;j++){
                m.box({x+1.6f*j,s*14.25f,29.f},{.63f,.75f,9.9f},plate(m));
            }
            if(m.rnd()>.74f)m.box({x,s*16.2f,37.76f},{1.14f,.43f,.77f},0xf6e1bc,Beacon);
            if(m.rnd()<.32f)m.box({x+2.f,s*11.f,38.5f},{m.rand(2,5),4.2f,m.rand(1,2.7f)},plate(m));
        }
        m.pipe({rear,s*6.6f,38},{83,s*6.6f,38},.7f,light);
        crawler(m,V3{0,s*22,0},34);
        m.beam({0,s*27,13},{0,s*8,26},11,steel,Steel,9);
        m.box({0,s*27,16},{20,7,4},plate(m));
        tower(m,s,small);
    }
    if(small){
        for(int k:{-3,3}){
            float y=k*4.17f;
            m.beam(support(true,-1,0,y,120.46f),support(true,1,0,y,120.46f),.291f,light,Zinc);
            m.beam(support(true,-1,0,y-.84f,120.46f),support(true,1,0,y-.84f,120.46f),.17f,steel);
        }
        m.beam({-21.f,0,34},{21.f,0,74},5.3f,steel,Steel,4.6f);
        // Side-mounted service winches and vertical support shoes.
        for(float side:{-1.f,1.f}){
            for(float end:{-1.f,1.f}){
                m.box({end*10,side*28.3f,8.5f},{23,7,6.8f},dark);
                m.box({end*10,side*28.3f,5.4f},{24,8,.6f},light);
                m.beam({end*10,side*23.5f,21},{end*12,side*32.f,9},8,steel,Steel,5);
            }
            m.beam({6,side*31.4f,20.6f},{6,side*34.f,3.3f},8,0xc9d1cf,Zinc,3.61f);
            m.box({6,side*35.6f,11.4f},{8.11f,2.91f,13.76f},0x9da7a8,Zinc);
            m.box({6,side*34.f,4.18f},{10.18f,6.45f,2.43f},rail);
            m.box({-14,side*32.f,12.71f},{4.11f,3.7f,3.1f},0xc4d5dc,Headlight);
        }
        m.beam({21.f,0,34},{-17.f,0,74},5.3f,steel,Steel,4.6f);
    }
    // Worn outer flanges and snow breaks on the service deck.
    for(float s:{-1.f,1.f}){
        for(int k=0;k<19;k++){
            float x=rear+3.5f+k*(83.f-rear)/19.f;
            m.box({x,s*16.53f,25.f},{10.9f,.31f,1.02f},plate(m));
            m.box({x,s*16.37f,30.94f},{10.6f,.74f,.81f},light);
            m.beam({x-4.9f,s*16.27f,25.4f},{x+3.6f,s*16.27f,32.7f},.621f,steel);
            if(k%3==0)m.box({x,s*16.73f,32.07f},{4,.39f,.56f},0xc4a66e);
        }
        m.pipe({rear,s*17,24.39f},{82,s*17,24.39f},.42f,rail);
        m.box({0,s*29.f,13},{14,9,3},dark);
        m.beam({0,s*36.f,6},{0,s*25.f,18},11.7f,0x696f6e,Steel,1.74f);
        for(float h:{23.f,32.f}){
            m.pipe({81,s*21.1f,h},{101,s*21.1f,h+1},.717f,rail);
            m.box({83,s*21.77f,h},{4.31f,.23f,1.86f},brown);
        }
        m.box({99,s*21.47f,24},{8,.91f,12},dark);
        m.box({105,s*18.16f,35.7f},{6,3.82f,5.33f},steel);
        m.beam({97,s*19.54f,40.18f},{109,s*19.54f,34.22f},1.34f,light);
        m.pipe({101,s*19.45f,33},{107,s*19.45f,31},.493f,light);
    }
    m.beam({99,0,40.52f},{111,0,31.7f},34,0x3a4143,Steel,1.47f);
    for(float j:{-16.f,-13.f,13.f,16.f})m.beam({99,j,41.47f},{111,j,32.73f},.811f,steel);
    m.box({(79.f+rear)*.5f,0,37.75f},{79.f-rear,11.6f,.67f},dark);
    for(float side:{-1.f,1.f}){
        for(int k=0;k<5;k++){
            float y=(6.11f+k*.96f)*side;
            m.pipe({rear+24,y,38.48f},{83,y,38.36f},.32f,k%2?dark:rail,Steel,6);
        }
        for(int j=0;j<46;j++){
            float x=rear+21.3f+(58.f-rear)*j/46.f;
            if(j%7<5)m.box({x,side*14.12f,38.61f},{3.46f,2.13f,.23f},j%3?0x4e5659:rail);
            if(j%4)m.box({x,side*8.21f,39.06f},{.22f,5.11f,.32f},dark);
            if(j%11<2)m.box({x,side*12.2f,38.87f},{2.6f,2.28f,.31f},0x8b969b);
            m.box({x,side*16.09f,37.69f},{3.37f,.47f,.72f},j%3==1?steel:dark);
        }
        if(small){
            m.beam({rear,side*15,32.92f},{rear+55,side*15,33.19f},3.94f,0x2f3738);
            m.beam({rear,side*18,29.f},{rear+55,side*18,28.f},1.67f,light);
            m.box({rear+20,side*9,47.98f},{29.4f,14.f,2.83f},dark);
            for(int j=0;j<9;j++)m.box({rear+9.f+j*3.03f,side*9,49.53f},{1.31f,12.3f,.51f},steel);
        }
    }
    m.pipe({0,0,13},{0,0,23},22.4f,steel,Steel,24);
    for(int j=0;j<64;j++)m.box({m.rand(rear+3.f,76),m.rand(-5,5),38.41f},{m.rand(.6,6),m.rand(.5,3),.81f},plate(m));
    for(int j=0;j<17;j++)m.box({m.rand(rear+7,rear+39),m.rand(-12,12),41},{m.rand(2,9),m.rand(1,9),m.rand(4,13)},plate(m));
    m.box({rear+18,0,40},{27,29,5},plate(m));
    // Counterweights on two levels, power units and cable racks.
    m.box({rear+12.3f,0,41.3f},{27,31.87f,6.8f},0x343f44);
    for(float side:{-1.f,1.f}){
        for(int k=0;k<11;k++){
            m.box({rear+.61f+k*2.37f,side*16.21f,43.8f},{1.87f,.81f,9.91f},k%4?steel:light);
            if(k%4==3)m.box({rear+1.54f+k*2.37f,side*16.67f,47.2f},{.57f,.42f,.47f},0xcadce0,Headlight);
        }
        m.box({rear+15,side*16.1f,44.7f},{30,.67f,1.41f},light);
        for(int n=0;n<4;n++)m.box({rear+23.f,side*(5.83f+n*1.33f),48.43f},{.43f,.56f,.37f},0xb2c4cc,Headlight);
        m.pipe({rear+5.1f,side*7.6f,45.f},{rear+5.1f,side*7.6f,50.7f},3.13f,steel,Steel,16);
        m.pipe({rear+5.1f,side*7.6f,50.7f},{rear+5.1f,side*7.6f,51.1f},3.27f,dark,Steel,16);
        m.beam({rear+2,side*14.f,49},{rear+26,side*14.f,48},3.1f,light,Steel,.61f);
        m.box({rear+18,side*4.3f,49.4f},{8,7.4f,5.7f},dark);
        m.box({rear+18,side*4.3f,52.3f},{8.6f,7.89f,.87f},steel);
        for(int j=0;j<7;j++)m.box({rear+18,side*8.17f,48+j*.62f},{7.2f,.38f,.33f},rail);
        m.box({rear+56.f,side*16.14f,34.57f},{112.f,1.1f,1.46f},light);
        for(int j=0;j<15;j++)m.box({19+j*3.9f,side*15.7f,36.27f},{3.54f,1.1f,1.66f},j%4?light:steel);
        m.box({38.5f,side*13.18f,38.08f},{75.f,4.66f,.79f},rail);
        m.pipe({22.7f,side*11.1f,38.6f},{83.f,side*11.1f,38.6f},.49f,steel);
        m.beam({13.f,side*23.17f,19.4f},{24.46f,side*24.1f,9.46f},6.21f,0xa1a8aa,Steel,1.7f);
        m.beam({24.46f,side*24.1f,9.46f},{16.7f,side*24.1f,9.46f},5.41f,rail);
    }
    if(small){
        // Lower frame, which straddles the crawler trucks.
        for(float side:{-1.f,1.f}){
            m.box({-2,side*23.3f,5.2f},{44,15,8.8f},dark,Rubber);
            m.box({-1,side*27.f,11.f},{40,6.81f,5.38f},steel);
            m.box({0,side*29.f,13.f},{12,5.f,18.3f},0x384447);
            m.box({0,side*31.8f,11.73f},{10,1.81f,15.21f},rail);
            m.beam({-21,side*17,24.6f},{-9,side*31,13},4.66f,dark,Steel,7);
            m.beam({7,side*22,22.6f},{7,side*31,15},6.89f,steel,Steel,7.1f);
            for(int j=0;j<6;j++){
                float x=-16.7f+j*6.13f;
                m.box({x,side*31.9f,7.9f},{4.81f,1.6f,2.43f},0x2a363c);
            }
        }
    }
    // Frame stiffeners on the fore and aft hull. The top of the tower
    // is pitched aft, the walkways follow the long axis of the conveyor.
    for(float side:{-1.f,1.f}){
        if(small){
            m.beam({-26.f,side*16.41f,36.71f},{-118.f,side*16.41f,38.59f},1.11f,light);
            m.box({-44,side*11.35f,38.76f},{32.7f,7.1f,.54f},0x89969b);
            m.beam({-82,0,39},{-22,0,39},16,0x515a5d,Steel,1.67f);
            for(int i=0;i<23;i++){
                float x=-80.f+2.37f*i;
                m.beam({x,-12.2f,40.38f},{x,12.2f,40.38f},1.f,i%2?rail:steel,Steel,.64f);
            }
            m.beam({0,side*15.3f,24.79f},{-88.7f,side*15.3f,18.72f},5.63f,steel,Steel,3.68f);
        }else{
            m.beam({13.f,side*15.6f,26.f},{96.4f,side*22.61f,32.76f},3.23f,0x455359,Steel,13.47f);
            m.beam({10.f,side*15.9f,20.f},{96.4f,side*23.11f,25.33f},3.86f,rail,Steel,1.31f);
            m.beam({10.f,side*16.3f,32.1f},{96.4f,side*22.91f,38.11f},3.33f,0x8b979a,Steel,1.86f);
            m.beam({19.f,side*16.8f,32.21f},{96.4f,side*21.81f,37.91f},2.16f,steel,Steel,2.81f);
            m.beam({26.f,side*17.4f,34.21f},{88.4f,side*21.91f,38.11f},2.66f,light,Steel,1.71f);
            m.beam({10.3f,side*17.2f,31.68f},{95.6f,side*24.f,38.22f},.47f,steel);
            for(int j=0;j<13;j++){
                float x=12+j*6.43f,y=side*(16.38f+j*.56f),z=19.8f+j*.426f;
                m.beam({x,y,z},{x,y,z+12.2f},1.41f,steel);
                m.beam({x,y,z+11.3f},{x+6.3f,y+.42f*side,z+2},1.23f,j%2?0x334149:rail);
                m.box({x+3.1f,y+.89f*side,z+10.86f},{5.27f,.49f,1.47f},j%3?0x6a7373:0x9d8971);
                if(j%4==2)m.box({x+3.1f,y+1.19f*side,z+10.71f},{2.16f,.29f,.57f},0xb3bbc2);
            }
            // Drive enclosure and the bolted edges of the bucket guard.
            m.box({94.f,side*21.77f,35.2f},{12.4f,5.5f,8.32f},0x414c4f);
            m.box({95.f,side*24.62f,36.1f},{9.27f,.52f,4.32f},0x252e31,Window);
            m.box({94.f,side*22.07f,39.64f},{13.11f,6.46f,1.19f},0x899298);
            m.beam({99,side*25,37.84f},{103.4f,side*25,34.f},1.36f,rail);
            m.box({100.f,side*23.3f,27.76f},{17.21f,3.61f,13.78f},0x83735e);
            m.box({99.f,side*25.4f,33.33f},{15.2f,1.21f,2.46f},0x988565);
            m.box({102.1f,side*25.4f,25.69f},{17.61f,.57f,3.66f},dark);
            for(int i=0;i<12;i++){
                float x=92.7f+1.28f*i;
                m.box({x,side*25.18f,31.32f},{.54f,.76f,3.12f},i%3==0?rail:light);
                m.box({x,side*25.18f,22.47f},{.47f,.77f,1.85f},i%3==1?steel:light);
            }
            m.pipe({107.2f,side*25.53f,42.7f},{107.2f,side*25.53f,21.2f},.54f,light);
            for(int i=0;i<6;i++){
                float a=i*.259f,b=a+.26f;
                V3 L={104.1f+14.7f*sinf(a),side*24.47f,26.f+15.3f*cosf(a)};
                V3 R={104.1f+14.7f*sinf(b),side*24.47f,26.f+15.3f*cosf(b)};
                m.beam(L,R,3.26f,i%2?0xad966e:0x8e836b,Steel,2.53f);
                m.beam(L+V3{0,side*1.9f,0},R+V3{0,side*1.9f,0},.7f,light);
                m.box(L+V3{0,side*2.2f,0},{.81f,.56f,.84f},rail);
            }
            m.beam({111.f,side*17,41.9f},{118.f,side*17,27.77f},.94f,0x96978e,Steel,1.36f);
            for(float j:{9.f,12.41f,15.81f})m.beam({99.f,side*j,44},{109.1f,side*j,40.9f},.66f,0x7c8484);
        }
    }
    m.beam({109.4f,0,42.5f},{119.3f,0,23.6f},33.1f,0x40484b,Steel,2.66f);
    m.beam({109.6f,0,43.32f},{110.5f,0,41.6f},35.7f,0x6e746e,Steel,.74f);
    for(float y:{-15.66f,-13.1f,13.1f,15.66f})
        m.beam({110.7f,y,42.87f},{120.f,y,23.87f},.74f,0x888a81);
    // Protected shaft ducts, control cabinet, edges and beacons.
    auto old=m.rng;
    for(float side:{-1.f,1.f}){
        m.beam({88.f,side*15.3f,37.5f},{88.f,side*15.3f,20.f},1.63f,rail);
        for(int j=0;j<32;j++){
            float x=rear+7.f+5.3f*j;
            m.beam({x,side*16.47f,34.31f},{x+4.32f,side*16.47f,25.f},.61f,j%2?light:steel);
            m.box({x+2.21f,side*16.79f,36.08f},{3.52f,.23f,1.24f},j%6?steel:0x8a7d5e);
            if(j%4==0)m.box({x+3.f,side*16.63f,36.f},{1.24f,.21f,.34f},0xb1c6cb,Headlight);
        }
        for(int j=0;j<15;j++){
            float x=rear+2.f+j*1.83f;
            m.box({x,side*8.9f,47.4f},{1.f,9.16f,5.1f},j%2?steel:0x445860);
            m.box({x,side*14.3f,48.9f},{1.35f,1.64f,.71f},0x283339);
            if(j%2)m.box({x,side*15.71f,46.67f},{.71f,.47f,.34f},0x9eafaf,Headlight);
        }
        m.box({rear+8,side*13.26f,47.3f},{9.71f,3.2f,4.26f},dark);
        m.box({rear+8,side*13.26f,49.7f},{11.3f,3.9f,.7f},steel);
        m.box({rear+8,side*15.21f,48.1f},{8.2f,.31f,.77f},0x515f63,Window);
        m.pipe({rear+3.1f,side*14.66f,41},{rear+3.1f,side*14.66f,53.4f},.47f,light);
        m.light({rear+3.1f,side*14.66f,53.4f},{.52f,0,-1},3.41f,.68f,2);
        m.light({93.73f,side*16.7f,49.4f},{.73f,0,-1},3.47f,.66f,2);
        m.light({5,side*17.81f,33.57f},{.41f,.09f*side,-1},3.21f,.63f,2);
    }
    m.rng=old;
    // Curved cutting head, cheeks, teeth, housing and service lines.
    m.pipe({97,-18,23},{97,18,23},16.5f,dark,Rubber,24);
    for(int k=0;k<21;k++){
        float a=k*.17f-.19f;
        float x=97+16.6f*sinf(a),h=23+16.6f*cosf(a);
        m.box({x,0,h},{1.7f,37.4f,1.64f},plate(m));
        for(float s:{-1.f,1.f}){
            m.box({x,s*17.6f,h},{3.8f,3.13f,3.9f},k%5==1?light:brown);
            if(k%2==0)m.box({x+1.f,s*14.f,h-1.f},{4.f,2.3f,2.46f},dark);
        }
    }
    for(float s:{-1.f,1.f}){
        m.box({91,s*17,24},{17,6,14},steel);
        m.box({88,s*17,27},{10,7.3f,8},brown);
        m.box({91,s*17,17},{28,8,2.76f},rail);
        m.pipe({99,s*17,24},{99,s*21,24},6.78f,plate(m),Steel,16);
        for(int k=0;k<6;k++)m.box({84+k*1.24f,s*20.73f,27},{.6f,.62f,6.23f},dark);
        m.box({88,s*19,35},{11,6,7},plate(m));
        m.box({88,s*22,35.2f},{9,.67f,3},dark,Window);
        m.box({88,s*19,39},{12,7,.7f},rail);
    }
    // Curved shield over the digging wheel. Narrow access walkways down its sides.
    m.beam({103,0,39},{115,0,25},33.1f,0x414946,Steel,2.44f);
    m.beam({115,0,25},{114,0,12},32.1f,0x2a3639,Steel,1.4f);
    for(float s:{-1.f,1.f}){
        // Pivot cheeks and access canopies are on opposite sides of the wheel.
        float cx=96.1f+1.65f*s,cy=-7.87f+s*13.13f,h=54.41f+1.17f*s;
        V3 q={cx,cy,h};
        m.box(q,{6.57f,10.93f,.73f},light);
        for(int n=-2;n<=2;n++)m.box(q+V3{0,2.11f*n,.32f},{6.73f,.43f,.36f},steel);
        m.box({cx,cy,46.03f},{2.1f,4.27f,h-38.f},steel);
        m.beam({cx,cy,40.21f},{90.3f,s*16.31f,35.1f},3.61f,dark,Steel,2.21f);
        for(float d:{-1.f,1.f}){
            m.beam(q+V3{0,d*5.2f,-.36f},q+V3{0,d*1.51f,-5.12f},.54f,light);
            m.beam(q+V3{-.7f,d*1.38f,-1},q+V3{4.5f,d*1.38f,-12.4f},1.76f,steel);
            m.beam(q+V3{-9.3f,d*1.31f,-15.5f},q+V3{-.63f,d*1.38f,-6.3f},.43f,light);
            m.beam(q+V3{2.71f,d*.87f,-4.7f},q+V3{5.3f,d*.89f,-12.27f},.77f,light);
            m.box(q+V3{3.95f,.84f*d,-5.1f},{.38f,.31f,.47f},0xff9c91,Beacon);
        }
        for(int n=0;n<11;n++)m.beam(q+V3{-9.2f+.83f*n,-1.37f,n*.89f-15.5f},q+V3{-9.2f+.83f*n,1.37f,n*.89f-15.5f},.37f,rail);
        m.pipe(q+V3{2.77f,-2.35f,-5.1f},q+V3{2.77f,2.35f,-5.1f},1.74f,0x74695b,Steel,12);
        V3 hinge={98.3f,s*18.7f+.48f,45.75f};
        m.beam(hinge,hinge-V3{0,0,12},2.4f,0x8f806f,Steel,3.f);
        m.beam(hinge,hinge-V3{10,0,1.8f},1.26f,light);
        m.pipe(hinge-V3{0,1.52f,0},hinge+V3{0,1.52f,0},2.16f,0x998162,Steel,16);
        m.beam(hinge+V3{4.7f,0,-5.23f},hinge+V3{7.32f,0,-1.34f},.73f,0xc0c3c4,Zinc);
        m.beam(hinge+V3{10.7f,0,-5.23f},hinge+V3{13.32f,0,-1.34f},.79f,0xc0c3c4,Zinc);
        for(int k=0;k<4;k++){
            float a=.14f+.31f*k;
            m.beam({97+18.f*sinf(a),s*19.17f,23+18.2f*cosf(a)},
                   {97+18.f*sinf(a+.31f),s*19.17f,23+18.2f*cosf(a+.31f)},1.47f,0xb39b7f,Steel,1.91f);
        }
        for(int k=0;k<3;k++){
            float Y=(14.32f+1.13f*k)*s;
            m.beam({103,Y,40},{116,Y,26},.49f,k==2?light:steel);
            m.beam({116,Y,26},{115,Y,12},.49f,k==2?light:steel);
        }
        for(int k=0;k<4;k++)
            m.box({88.18f,s*20.1f,36.32f-k*1.43f},{11.16f,.784f,.264f},light);
    }
    m.beam({109,0,41},{118,0,20},35.3f,0x414644,Steel,1.64f);
    m.beam({110,0,40},{112,0,36},35.6f,0x323d40,Steel,1.36f);
    for(float v:{-16.f,-6.f,6.f,16.f}){
        m.beam({110,v,41},{119,v,20},.73f,rail);
        m.beam({110,v,41},{106,v,35},.64f,steel);
    }
    m.pipe({98.3f,-17.9f,46},{98.3f,22.7f,46},2.38f,0x6a675a,Steel,24);
    for(float side:{-1.f,1.f}){
        float y=-.4f+side*17.1f;
        m.pipe({98.3f,y-.67f,46},{98.3f,y+.67f,46},2.64f,0x989077,Steel,24);
        m.beam({98.3f,y,46.f},{95.3f,y,39},2.13f,light);
        m.box({96.f,y,41},{3.71f,3.11f,1.24f},0x817966);
        for(int j=0;j<4;j++)m.beam({103.f,y,42.f-j*3.61f},{115.f,y,25.f-j*2.41f},.689f,j?steel:light);
    }
    m.pipe({98.3f,-18.9f,45.7f},{98.3f,-17.37f,45.7f},2.79f,0xb69c80,Steel,16);
    m.pipe({101.57f,-18.9f,44.71f},{101.57f,22.21f,44.71f},.49f,light,Steel,8);
    m.beam({109.41f,-17.f,41.66f},{109.41f,22.3f,41.66f},1.11f,light);
    m.beam({107.1f,18.33f,40.4f},{117.21f,18.33f,22.f},9.73f,0x575957,Steel,2.43f);
    m.beam({106.9f,-16.31f,41.2f},{117.56f,-16.31f,22.f},1.77f,0x8f8f89,Steel,.85f);
    m.beam({110.4f,-16.71f,39.1f},{110.4f,22.f,39.1f},1.06f,0x454949);
    for(int k=-4;k<=5;k++)m.beam({101.41f,4.09f*k,40.11f},{109.41f,4.09f*k,41.47f},.67f,steel);
    m.box({98.3f,11.31f,48.46f},{.33f,.46f,.36f},0xf5645a,Beacon);
}
void machines(Builder &m){
    m.begin(17,32.6f);
    // Both booms are dimensioned in local machine coordinates. The basis
    // accounts for the deck grade and truss rake measured along the flyover.
    m.basis({20.2835f,-1577.775f,160.249f},0,29);
    m.X={.20756f,-.21667f,-.02817f};
    m.Y={.23306f,.22579f,.00103f};
    m.Z={-.02588f,.01641f,.30486f};
    deck(m,false);
    arm(m,V3{15.84f,-1572.12f,153.81f},.361f);
    m.basis({61.39f,-1425.478f,139.9465f},0,30);
    m.X={-.21625f,-.1567f,-.01789f};
    m.Y={.15461f,-.2597f,-.00453f};
    m.Z={.0023f,.0241f,.25093f};
    deck(m,true);
    arm(m,V3{63.89f,-1425.41f,132.93f},.314f);
    auto old=m.rng;
    m.box({25.5f,3.91f,19.61f},{5.21f,5.11f,5.11f},0xc1c5bc,Headlight);
    m.light({25.5f,2.17f,20.2f},{0,-.14f,-1},25.6f,1.f,3);
    m.rng=old;
    m.finish();
}
}
