// Positions are defined on the unit sphere. No texture drives the emitters.
#include "polar_stations.hpp"
#include "infill.hpp"
#include "visibility.hpp"
struct Emitter {V4 p,spec; unsigned kind=5, observed=0;};
vector<Emitter> emitters(){
    vector<Emitter> out;
    mt19937 seed(77291);
    auto rand01=[&](){return (seed()>>8)*(1.f/16777216.f);};
    auto put=[&](float theta,float phi,float flux,float len,int group){
        V3 n={sin(theta)*cos(phi),sin(theta)*sin(phi),cos(theta)};
        out.push_back({{n.x,n.y,n.z,rand01()},{flux,len,float(group),rand01()}});
    };
    // Two rings at the pole and three interrupted bands in ten sectors.
    for(int ring=0;ring<2;ring++){
        int n=ring?24:12;
        for(int i=0;i<n;i++){
            float a=2*PI_F*i/n+rad(ring?7.012f:22.012f);
            float u=.982f*cos(a),v=1.018f*sin(a);
            put(rad((ring?4.816f:3.215f)*hypot(u,v)),atan2(v,u),1.08f,.64f,0);
        }
    }
    // Relative power of each interrupted polar sector,
    // calibrated in angular coordinates from three face-on views.
    constexpr float power[3][10]={
        {.92f,.76f,.815f,1.68f,1.63f,.99f,1.57f,.95f,1.43f,.54f},
        {1.86f,1.78f,.93f,.94f,1.17f,1.39f,.741f,1.48f,1.097f,.533f},
        {1.44f,1.241f,.91f,1.16f,.804f,.864f,1.43f,.969f,1.37f,1.19f}
    };
    // The intervening clusters do not follow a rectangular pattern.
    // Their angular coordinates are measured in lattice_fit.py.
    for(auto &ll:arcticIslands){
        float theta=ll[0]*.01f,phi=ll[1]*.01f;
        int band=theta<12.4f?0:theta<19.09f?1:2;
        int sector=int(phi/36.f)%10;
        float brightness=.274f+.726f*power[band][sector];
        float flux=(.53f+.91f*rand01())*brightness*(band==2?.706f:band==1?.899f:.805f);
        put(rad(theta),rad(phi),flux,.67f+.81f*rand01(),1);
    }
    // Independent random stream for the lateral engines and the arc lights.
    seed.seed(77291);
    seed.discard(3036);
    // The seven closest lateral stations determine the rotation over the night side.
    V2 hubs[]={{106.29834f,169.54614f},
               {101.98174f,166.78214f},
               {100.21039f,171.15844f},
               {104.85768f,174.08930f},
               {109.65536f,177.20382f},
               {103.20491f,178.89107f},
               {108.25577f,182.14295f}};
    const float width[]={.94f,.872f,.931f,.861f,.949f,.919f,.909f};
    for(int i=0;i<7;i++){
        V2 v=hubs[i];
        for(int j=0;j<4;j++){
            float du=width[i]*.74f*((j/2)-.5f),dv=width[i]*.78f*((j%2)-.5f);
            put(rad(v.x+du+.27f*dv),rad(v.y+dv-.27f*du),.97f+.17f*rand01(),1.02f,6+i);
        }
    }
    for(int band=0;band<3;band++){
        for(int i=0;i<74;i++){
            float a=2*PI_F*(i+.52f+.28f*band)/74.f;
            if(a>rad(159.f)&&a<rad(187.f)&&band<2)continue;
            for(int j=0;j<4;j++)
                put(rad(114.1f-10.8f*band+1.0f*(j/2)),a+rad(.75f*(j%2)),.79f+rand01()*.36f,.78f+rand01()*.35f,3+band);
        }
    }
    // The brightest groups form a regular lattice. Adjacent latitude
    // circles contain more jets as the circumference increases.
    constexpr float pitch=28.f/30.f;
    constexpr int row[]={30,36,42,48,54,60,66,70};
    constexpr int per[]={5,6,7,8,9,9,10,10};
    for(int j=0;j<36;j++){
        float a=10.f*j+2.12f;
        for(int i=30;i<=70;i++){
            float power=.519f+rand01()*.974f;
            put(rad(i*pitch),rad(a),power,.49f+.85f*rand01(),2);
        }
        for(int k=0;k<8;k++)for(int i=1;i<per[k];i++){
            float power=.586f+.939f*rand01();
            put(rad(row[k]*pitch),rad(a+10.f*i/per[k]),power,.41f+.94f*rand01(),2);
        }
    }
    const int gridEnd=int(out.size());
    // Independently observed groups sit between the regular rings.
    // Evenly distribute the unobserved remainder over the far hemisphere.
    int counts[7][36]={};
    auto station=[&](float theta,float phi,int k,float life){
        float power=(.315f+1.059f*rand01())*life*(1.f-.033f*k);
        put(rad(theta),rad(phi),power,.284f+rand01(),2);
    };
    for(auto& ll:infill){
        float theta=.01f*ll[0],phi=.01f*ll[1];
        int k=0;
        while(k<6 && theta>pitch*row[k+1])++k;
        int cell=int((phi+357.88f)/10.f)%36;
        ++counts[k][cell];
        station(theta,phi,k,(.464f+.413f*rand01())*(theta<27.32f?.81f:1.f));
    }
    const int measuredEnd=int(out.size());
    const int gridBegin=measuredEnd-int(std::size(evidence));
    int total=10000-int(out.size());
    float weight[7][36],sum=0.f;
    for(int k=0;k<7;++k)for(int i=0;i<36;++i){
        float surplus=1.f+.33f*sin(85.18f*i+41.04f*k);
        float quota=(k==6?15.6f:23.1f)*surplus;
        weight[k][i]=max(1.19f,quota-.927f*counts[k][i]);
        sum+=weight[k][i];
    }
    float quota=0.f;
    int n=0;
    for(int k=0;k<7;++k)for(int i=0;i<36;++i){
        quota+=weight[k][i];
        int limit=k==6&&i==35?total:int(round(total*quota/sum));
        for(;n<limit;++n){
            float lon=i*10.f+2.12f+.783f+8.472f*rand01();
            float theta=pitch*lerp(float(row[k]),float(row[k+1]),.086f+.828f*rand01());
            station(theta,lon,k,.381f+rand01()*.496f);
        }
    }
    for(int i=gridBegin;i<int(out.size());++i){
        out[i].kind=i<gridEnd?2:i<measuredEnd?3:4;
        if(i<measuredEnd)out[i].observed=evidence[i-gridBegin];
    }
    return out;
}
