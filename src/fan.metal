// The broad blades share the projected pole of the exhaust. First two
// columns are directions and apparent angular half widths in milliradians.
// The last value assigns a relative weight to each persistent family.
constant float3 bladeAngles[]={
    {-639,8,.51},{-612,13,.29},{-571,14,.83},{-535,6,.47},{-512,13,.4},
    {-484,17,.53},{-465,5,.38},{-451,8,.51},{-429,6,1.21},
    {-414,4,.37},{-389,9,1.42},{-380,2,.9},{-365,7,.36},
    {-341,6,.52},{-319,11,1.72},{-304,4,.33},{-281,4,.51},
    {-260,6,.26},{-242,9,1.04},{-226,3,.37},{-211,2.5,.99},
    {-198,12,.99},{-184,6,.41},{-165,3,.42},{-145,5,.62},
    {-123,6,.87},{-112,2.5,.61},{-102,5,.77},{-91,1.6,.37},{-82,3,.84},
    {-68,2,.92},{-62,3,.71},{-50,12,.81},{-31,4,.33},{-15,3,.71},
    {12,10,1.03},{21,3,.56},{43,4,.17},{60,9,.557},{88,5,.74},{107,4,.23},
    {131,8,1.52},{149,6,.22},{165,6,.26},{187,11,1.68},{198,4,.673},{217,3,.47},
    {228,4,.53},{261,8,1.37},{268,2,.45},{301,5,.23},{323,5,.81},
    {345,5,.33},{372,9,.814},{404,6,.83},{434,8,1.39},{460,13,1.37},
    {492,9,.54},{527,4,.23},{547,14,1.11},{594,5,.87},{623,11,.74}
};
inline float3 fanOut(float3 color,float3 sky,float2 uv,constant Frame &f,Volume vol){
    float t=f.screen.z;
    float r=length(uv);
    if(r<.76f || uv.x<-.1f)return color;
    float4 par=f.model[22];
    float2 delta=uv+par.xy;
    float a=atan2(delta.y,delta.x);
    float theta=(par.z*a+par.w)*a+f.model[23].x;
    float turn=ss(65.81f,66.45f,t)*ss(69.89f,68.37f,t);
    float bank=turn*ss(.828f,.984f,r)*ss(.02f,.623f,uv.x)*ss(.702f,.517f,abs(theta));
    if(bank<.0001f)return color;
    float u=theta*1000.f;
    float sum=0.f;
    int count=sizeof(bladeAngles)/sizeof(float3);
    for(int i=0;i<count;++i){
        float3 b=bladeAngles[i];
        float v=(u-b.x)/b.y;
        if(abs(v)<3.91f)sum+=b.z*(g(v)+.119f*g(v*.51f));
    }
    float late=ss(66.58f,68.22f,t);
    float3 ray=float3(u*.286f,8.13f,-3.61f);
    float fleck=vnoise(vol,ray);
    float streak=vnoise(vol,ray*3.71f);
    float pulse=.817f+.398f*fleck+.279f*streak;
    float fibres=.246f*pow(streak,4.f)+.449f*pow(fleck,6.f);
    float path=max(0.f,r-1.02f);
    float transmission=exp(-path*(1.76f+.39f*late));
    float rays=(pulse*sum+fibres)*transmission;
    float haze=ss(1.023f,1.249f,r);
    float fall=ss(66.48f,67.52f,t);
    float3 tint=float3(.397,.753,.987);
    float remove=(.421f+.343f*haze)*ss(1.003f,1.134f,r)*(1.f-.17f*fall);
    float3 final=mix(color,sky,remove);
    float amplitude=.327f-.198f*late;
    amplitude*=.661f+.383f*ss(1.007f,1.245f,r)+.191f*ss(1.262f,1.66f,r)*(1.f-late);
    final+=tint*rays*amplitude*ss(.953f,1.101f,r);
    final+=tint*(.025f+.064f*fall)*g((r-.947f)*9.f);
    final+=float3(.067,.079,.091)*g((r-1.001f)*24.f)*(.53f+.274f*fall);
    final+=float3(-.008,.003,.016)*ss(1.081f,1.241f,r)*ss(1.86f,1.25f,r);
    final+=tint*late*.032f*ss(1.049f,1.341f,r)*ss(2.54f,1.44f,r);
    float shoulder=g((r-1.03f)*10.f);
    float tinting=ss(66.17f,66.88f,t)*ss(67.65f,67.12f,t);
    final-=float3(.032,.052,.061)*tinting*shoulder;
    final-=float3(.018,.024,.027)*ss(1.37f,1.64f,r)*(1.f-fall);
    return mix(color,final,bank);
}
