// All inputs to the renderer are scalar parameters, meshes and seeded noise.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <cstdio>
#include <chrono>
#include <fstream>
#include <string>
#include "camera.hpp"
#include "lights.hpp"
#include "surface.hpp"
#include "mesh.hpp"
#include "curtain.hpp"

using Texture=id<MTLTexture>;
using Buffer=id<MTLBuffer>;
using Compute=id<MTLComputePipelineState>;
using Render=id<MTLRenderPipelineState>;
using Command=id<MTLCommandBuffer>;
static id<MTLDevice> gpu;
static id<MTLLibrary> lib;
static id<MTLCommandQueue> cmdQueue;
static MTLSize size(int w,int h){return MTLSizeMake(w,h,1);}
static Texture texture(int w,int h,MTLPixelFormat fmt=MTLPixelFormatRGBA16Float){
    auto td=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:w height:h mipmapped:NO];
    td.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite|MTLTextureUsageRenderTarget;
    td.storageMode=MTLStorageModePrivate;
    return [gpu newTextureWithDescriptor:td];
}
static Texture noiseVolume(){
    const int n=128;
    auto desc=[MTLTextureDescriptor new];
    desc.textureType=MTLTextureType3D;
    desc.width=n;desc.height=n;desc.depth=n;
    desc.pixelFormat=MTLPixelFormatRGBA8Unorm;
    desc.usage=MTLTextureUsageShaderRead;
    auto tex=[gpu newTextureWithDescriptor:desc];
    vector<unsigned char> noise(n*n*n*4);
    mt19937 seed(32761);
    for(auto &i:noise)i=seed()>>24;
    [tex replaceRegion:MTLRegionMake3D(0,0,0,n,n,n) mipmapLevel:0 slice:0 withBytes:noise.data() bytesPerRow:n*4 bytesPerImage:n*n*4];
    return tex;
}
static void check(id item,NSError *err,NSString *name){
    if(!item){ NSLog(@"%@  %@",name, err.localizedDescription);exit(1); }
}
static Compute kernel(NSString *name){
    auto f=[lib newFunctionWithName:name];check(f,nil,name);
    NSError *err=nil;
    auto s=[gpu newComputePipelineStateWithFunction:f error:&err];check(s,err,name);
    return s;
}
static Render additive(NSString *vs,NSString *fs){
    MTLRenderPipelineDescriptor *desc=[MTLRenderPipelineDescriptor new];
    desc.vertexFunction=[lib newFunctionWithName:vs];
    desc.fragmentFunction=[lib newFunctionWithName:fs];
    auto target=desc.colorAttachments[0];
    target.pixelFormat=MTLPixelFormatRGBA16Float;
    target.blendingEnabled=YES;
    // The site pass reads the alpha channel as ray distance. Let subsequent
    // worklights test the same scene, even where their proxy quads overlap.
    if([fs isEqualToString:@"siteLightFS"]){
        target.sourceAlphaBlendFactor=MTLBlendFactorZero;
        target.destinationAlphaBlendFactor=MTLBlendFactorOne;
    }
    target.sourceRGBBlendFactor=MTLBlendFactorOne;
    target.destinationRGBBlendFactor=MTLBlendFactorOne;
    NSError *err=nil;
    auto s=[gpu newRenderPipelineStateWithDescriptor:desc error:&err];check(s,err,vs);
    return s;
}
static void run(Command cmd,Compute op,const Frame&f,initializer_list<Texture> textures){
    auto e=[cmd computeCommandEncoder];[e setComputePipelineState:op];
    [e setBytes:&f length:sizeof(f) atIndex:0];
    int i=0;
    for(auto tex:textures)[e setTexture:tex atIndex:i++];
    auto dest=*textures.begin();
    [e dispatchThreads:size((int)dest.width,(int)dest.height) threadsPerThreadgroup:size(16,8)];
    [e endEncoding];
}
static void glow(Command cmd,Render op,Texture dest,Buffer items,size_t count, const Frame&f,Texture air=nil,Texture volume=nil){
    auto pass=[MTLRenderPassDescriptor renderPassDescriptor];
    auto c=pass.colorAttachments[0];c.texture=dest;c.loadAction=MTLLoadActionLoad;c.storeAction=MTLStoreActionStore;
    auto e=[cmd renderCommandEncoderWithDescriptor:pass];
    [e setRenderPipelineState:op];
    [e setVertexBytes:&f length:sizeof(f) atIndex:0];
    [e setFragmentBytes:&f length:sizeof(f) atIndex:0];
    [e setVertexBuffer:items offset:0 atIndex:1];
    if(air)[e setVertexTexture:air atIndex:0];
    if(volume)[e setFragmentTexture:volume atIndex:0];
    [e drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4 instanceCount:count];
    [e endEncoding];
}
struct Studio {
    int W,H;
    Texture noise,scene,buffer,blur[6],rgb,accum;
    Buffer jets,readout,vertices,worklights;
    size_t nwork;
    vector<Part> parts;
    Texture depth,field,shadow,cliff,drift,wind,linerShadow,mist,clouds,shelf,front,midnight,polarStorm;
    void cloudField(Command cmd,const Frame &f,bool high=false){
        auto desc=[MTLTextureDescriptor new];
        desc.textureType=MTLTextureType3D;
        desc.pixelFormat=MTLPixelFormatRG8Unorm;
        desc.storageMode=MTLStorageModePrivate;
        desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
        desc.width=desc.height=f.screen.w>=12?1792:f.screen.w>=4?1344:1024;
        if(high){
            desc.width=desc.height=f.screen.w>=12?2016:f.screen.w>=5?1616:1232;
            desc.depth=64;
            shelf=[gpu newTextureWithDescriptor:desc];
            run(cmd,kernel(@"stratus"),f,{shelf,noise});
        }else{
            desc.depth=105;
            clouds=[gpu newTextureWithDescriptor:desc];
            run(cmd,kernel(@"anvil"),f,{clouds,noise});
        }
    }
    void weatherBand(Command cmd,const Frame &f,bool dark=false,bool polar=false){
        auto desc=[MTLTextureDescriptor new];
        desc.textureType=MTLTextureType3D;
        desc.pixelFormat=MTLPixelFormatRG8Unorm;
        desc.storageMode=MTLStorageModePrivate;
        desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
        desc.width=f.screen.w>=12?1712:1248;
        desc.height=f.screen.w>=12?2048:1616;
        desc.depth=f.screen.w>=12?49:37;
        if(polar){
            desc.width=f.screen.w>=12?1280:960;
            desc.height=f.screen.w>=12?1920:1440;
            desc.depth=f.screen.w>=12?41:31;
            polarStorm=[gpu newTextureWithDescriptor:desc];
            run(cmd,kernel(@"stormVolume"),f,{polarStorm,noise});
        }else if(dark){
            desc.width=f.screen.w>=12?1232:962;
            desc.height=f.screen.w>=12?2048:1744;
            midnight=[gpu newTextureWithDescriptor:desc];
            run(cmd,kernel(@"blueWeather"),f,{midnight,noise});
        }else{
            front=[gpu newTextureWithDescriptor:desc];
            run(cmd,kernel(@"weatherFront"),f,{front,noise});
        }
    }
    Compute integratedSnow,integratedDust,integratedMist;
    void volumeField(Command cmd,const Frame &f,Texture __strong &volume,Compute __strong &integrator,NSString *name){
        if(!volume){
            auto desc=[MTLTextureDescriptor new];
            desc.textureType=MTLTextureType3D;
            desc.pixelFormat=MTLPixelFormatRGBA16Float;
            desc.storageMode=MTLStorageModePrivate;
            desc.usage=MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite;
            desc.width=f.screen.w>=12?640:f.screen.w>=4?480:352;
            desc.height=(desc.width*21+20)/40;
            desc.depth=f.screen.w>=12?161:f.screen.w>=4?129:97;
            if([name isEqualToString:@"yardVolume"])desc.depth=f.screen.w>=12?97:f.screen.w>=4?65:49;
            volume=[gpu newTextureWithDescriptor:desc];
            integrator=kernel(name);
        }
        run(cmd,integrator,f,{volume,noise});
    }
    Render solids,shadowPass;
    id<MTLDepthStencilState> ztest;
    void setMesh(id<MTLRenderCommandEncoder> e, const Frame &f, bool cast){
        [e setDepthStencilState:ztest];
        [e setRenderPipelineState:cast?shadowPass:solids];
        [e setVertexBytes:&f length:sizeof(f) atIndex:0];
        [e setVertexBuffer:vertices offset:0 atIndex:1];
        if(!cast){
            [e setFragmentBytes:&f length:sizeof(f) atIndex:0];
            [e setFragmentTexture:noise atIndex:0];
            [e setFragmentTexture:shadow atIndex:1];
        }
        for(auto p:parts)if(f.screen.z>=p.t0&&f.screen.z<p.t1)
            [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:p.begin vertexCount:p.count];
        [e endEncoding];
    }
    void meshScene(Command cmd,const Frame &f){
        if(f.screen.z<34.7f){
            auto sm=[MTLRenderPassDescriptor renderPassDescriptor];
            auto att=sm.depthAttachment;
            att.texture=shadow;att.loadAction=MTLLoadActionClear;
            att.storeAction=MTLStoreActionStore;att.clearDepth=0;
            setMesh([cmd renderCommandEncoderWithDescriptor:sm],f,true);
        }
        auto pass=[MTLRenderPassDescriptor renderPassDescriptor];
        auto color=pass.colorAttachments[0];
        color.texture=buffer;color.loadAction=MTLLoadActionClear;color.storeAction=MTLStoreActionStore;
        color.clearColor=MTLClearColorMake(0,0,0,0);
        auto z=pass.depthAttachment;
        z.texture=depth;z.loadAction=MTLLoadActionClear;z.storeAction=MTLStoreActionDontCare;z.clearDepth=0;
        setMesh([cmd renderCommandEncoderWithDescriptor:pass],f,false);
    }
    void prepareModels(Command cmd){
        Builder batch;build(batch);
        parts=batch.parts;
        nwork=batch.lamps.size();
        worklights=[gpu newBufferWithBytes:batch.lamps.data() length:sizeof(SiteLight)*nwork options:MTLResourceStorageModeShared];
        vertices=[gpu newBufferWithBytes:batch.verts.data() length:sizeof(Vertex)*batch.verts.size() options:MTLResourceStorageModeShared];
        fprintf(stderr,"%zu triangles\n",batch.verts.size()/3);
        auto z=[MTLDepthStencilDescriptor new];
        z.depthWriteEnabled=YES;z.depthCompareFunction=MTLCompareFunctionGreater;
        ztest=[gpu newDepthStencilStateWithDescriptor:z];
        auto zdesc=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatDepth32Float width:W height:H mipmapped:NO];
        zdesc.usage=MTLTextureUsageRenderTarget;zdesc.storageMode=MTLStorageModePrivate;
        depth=[gpu newTextureWithDescriptor:zdesc];
        auto d=[MTLRenderPipelineDescriptor new];
        d.colorAttachments[0].pixelFormat=MTLPixelFormatRGBA16Float;d.depthAttachmentPixelFormat=MTLPixelFormatDepth32Float;
        d.vertexFunction=[lib newFunctionWithName:@"geometryVS"];d.fragmentFunction=[lib newFunctionWithName:@"geometryFS"];
        NSError *err=nil;
        solids=[gpu newRenderPipelineStateWithDescriptor:d error:&err];check(solids,err,@"models");
        zdesc.width=3072;zdesc.height=3072;
        zdesc.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead;
        shadow=[gpu newTextureWithDescriptor:zdesc];
        auto sd=[MTLRenderPipelineDescriptor new];
        sd.depthAttachmentPixelFormat=MTLPixelFormatDepth32Float;
        sd.vertexFunction=[lib newFunctionWithName:@"shadowVS"];
        shadowPass=[gpu newRenderPipelineStateWithDescriptor:sd error:&err];check(shadowPass,err,@"shadow");
        // The first part is the static well. Rasterise it once in sunlight
        // coordinates. Its own shadow is independent of camera and shutter.
        zdesc.width=4096;zdesc.height=4096;
        linerShadow=[gpu newTextureWithDescriptor:zdesc];
        sd.vertexFunction=[lib newFunctionWithName:@"linerVS"];
        Render wellPass=[gpu newRenderPipelineStateWithDescriptor:sd error:&err];check(wellPass,err,@"liner");
        auto sm=[MTLRenderPassDescriptor renderPassDescriptor];
        auto att=sm.depthAttachment;
        att.texture=linerShadow;att.loadAction=MTLLoadActionClear;
        att.storeAction=MTLStoreActionStore;att.clearDepth=0;
        auto e=[cmd renderCommandEncoderWithDescriptor:sm];
        [e setDepthStencilState:ztest];
        [e setRenderPipelineState:wellPass];
        [e setVertexBuffer:vertices offset:0 atIndex:1];
        Part walls=parts.front();
        [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:walls.begin vertexCount:walls.count];
        [e endEncoding];
    }
    bool raisedPlateau=false;
    size_t njet;
    Compute space,landscape,reduce,film,add;
    Render jetpass,lightPass,curtainPass;
    Studio(int w,int h):W(w),H(h) {
        gpu=MTLCreateSystemDefaultDevice();
        if(!gpu){fprintf(stderr,"Metal device unavailable\n");exit(2);}
        cmdQueue=[gpu newCommandQueue];
        string source;
        for(string name:{"base.metal","haul.hpp","cumulus_profile.metal","sea_profile.metal","coast.metal","front_profile.metal","squall.metal","front.metal","blue_profile.metal","blue.metal","day.metal","curtain.metal","night_air.metal","port_profile.metal","jet_power.metal","fan.metal","storm_profile.metal","storm_cloud.metal","star_profile.metal","space.metal","shaft.metal","mesh.metal","apron.metal","site.metal","wall_profile.metal","outcrops.metal","bluff_profile.metal","cirque_profile.metal","summit_profile.metal","seracs.metal","gneiss.metal","alpine.metal","crown.metal","massif.metal","crags.metal","snow.metal","powder.metal","terrace_profile.metal","shoulders.metal","floe.metal","ranges.metal","weather.metal","terrain.metal","plume_air.metal","limb_air.metal","film.metal"}){
            ifstream in(name);
            if(!in){fprintf(stderr,"Missing %s\n",name.c_str());exit(1);}
            source+="\n#line 1 \""+name+"\"\n";
            source.append(istreambuf_iterator<char>(in),istreambuf_iterator<char>());
        }
        NSError *err=nil;
        lib=[gpu newLibraryWithSource:[NSString stringWithUTF8String:source.c_str()] options:nil error:&err];
        check(lib,err,@"compile");
        space=kernel(@"orbit");landscape=kernel(@"landscape");reduce=kernel(@"reduceRGB");film=kernel(@"develop");add=kernel(@"accumulate");
        jetpass=additive(@"beamVert",@"beamFrag");
        lightPass=additive(@"siteLightVS",@"siteLightFS");
        curtainPass=additive(@"curtainVS",@"curtainFS");
        noise=noiseVolume();
        scene=texture(w,h);buffer=texture(w,h);accum=texture(w,h);
        for(auto &level:blur){ w=(w+1)/2;h=(h+1)/2;level=texture(w,h);}
        rgb=texture(W,H,MTLPixelFormatRGBA8Unorm);
        auto lights=emitters();njet=lights.size();
        jets=[gpu newBufferWithBytes:lights.data() length:njet*sizeof(Emitter) options:MTLResourceStorageModeShared];
        readout=[gpu newBufferWithLength:W*H*4 options:MTLResourceStorageModeShared];
        fprintf(stderr,"Metal %s | %d x %d | %zu emitters\n",gpu.name.UTF8String,W,H,njet);
    }
    void render(float t,int ns){
        @autoreleasepool{
            auto cmd=[cmdQueue commandBuffer];
            Frame f;
            // Release the previous altitude's private textures before
            // allocating the next 3D field. All earlier frames have completed.
            if(t>26.1f){drift=nil;cliff=nil;}
            if(t>35.1f)wind=nil;
            if(t>54.6f){mist=nil;clouds=nil;}
            if(t>58.25f)shelf=nil;
            if(t>60.88f)front=nil;
            if(t>63.36f)midnight=nil;
            if(t>66.39f)polarStorm=nil;
            if(t>64.22f&&t<66.38f&&!polarStorm)weatherBand(cmd,camera(t,W,H,0,0,ns),false,true);
            if(t>59.82f&&t<63.28f&&!midnight)weatherBand(cmd,camera(t,W,H,0,0,ns),true);
            if(t>54.92f && t<60.8f && !front)weatherBand(cmd,camera(t,W,H,0,0,ns));
            if(t<26.f)volumeField(cmd,camera(t,W,H,0,0,ns),drift,integratedSnow,@"snowVolume");
            if(t>=17.95f && t<35.05f)volumeField(cmd,camera(t,W,H,0,0,ns),wind,integratedDust,@"yardVolume");
            if(t>=22.f && t<54.45f)volumeField(cmd,camera(t,W,H,0,0,ns),mist,integratedMist,@"wellVolume");
            if(t>=46.65f && t<54.45f && !clouds)cloudField(cmd,camera(t,W,H,0,0,ns));
            if(t>52.47f && t<58.2f && !shelf)cloudField(cmd,camera(t,W,H,0,0,ns),true);
            for(int k=0;k<ns;k++){
                float j=(k+.5f)/ns-.5f;
                float dx=ns==1?0.f:fmodf(.5f+(k+1)*.754877666f,1.f)-.5f;
                float dy=ns==1?0.f:fmodf(.5f+(k+1)*.569840296f,1.f)-.5f;
                float crisp=smooth(4.8f,6.1f,t)*(1.f-smooth(13.1f,14.55f,t));
                float shutter=.018f-.0062f*crisp-.0115f*smooth(59.f,60.78f,t)+.008f*smooth(64.f,65.f,t);
                float highSpeed=smooth(52.28f,54.08f,t)*(1.f-smooth(55.47f,56.03f,t));
                float nightIce=smooth(57.84f,58.98f,t)*(1.f-smooth(60.53f,61.41f,t));
                float summit=smooth(14.0f,16.45f,t)*(1.f-smooth(23.41f,24.42f,t));
                shutter=lerp(shutter,.0116f-.0064f*smooth(20.73f,22.41f,t),summit);
                float cables=smooth(24.48f,25.82f,t)*(1.f-smooth(30.23f,31.62f,t));
                shutter=lerp(shutter,.0053f,cables);
                float climbing=smooth(46.67f,47.82f,t)*(1.f-smooth(53.16f,54.23f,t));
                shutter=lerp(shutter,.0051f,climbing);
                shutter=lerp(shutter,.0032f,highSpeed);
                shutter=lerp(shutter,.00291f,smooth(55.3f,55.85f,t)*(1.f-smooth(57.87f,58.31f,t)));
                shutter=lerp(shutter,.0029f,nightIce);
                float flyby=smooth(61.47f,62.37f,t)*(1.f-smooth(63.68f,64.69f,t));
                shutter=lerp(shutter,.00131f+.0021f*smooth(63.31f,63.85f,t),flyby);
                float array=smooth(64.136f,64.55f,t)*(1.f-smooth(65.49f,65.97f,t));
                shutter=lerp(shutter,.00283f+.00184f*smooth(65.19f,65.66f,t),array);
                float polar=smooth(65.02f,65.72f,t)*(1.f-smooth(67.24f,68.28f,t));
                shutter=lerp(shutter,.00461f,polar);
                f=camera(t+shutter*j,W,H,dx,dy,ns);
                if(f.screen.z>=54.42f){
                    run(cmd,space,f,{scene,noise,shelf?shelf:noise,front?front:noise,midnight?midnight:noise,polarStorm?polarStorm:noise});
                    if(f.screen.z>56.06f&&f.screen.z<60.68f){
                        auto fibers=aurora(f);
                        if(!fibers.empty()){
                            Buffer aur=[gpu newBufferWithBytes:fibers.data() length:fibers.size()*sizeof(ThreadLight) options:MTLResourceStorageModeShared];
                            glow(cmd,curtainPass,scene,aur,fibers.size(),f);
                        }
                    }
                    if(f.screen.z>=62.4f)glow(cmd,jetpass,scene,jets,njet,f,noise);
                }else{
                    if(!vertices){
                        prepareModels(cmd);
                        field=texture(4096,4096,MTLPixelFormatRG16Float);
                        if(f.screen.z<44.8f)run(cmd,kernel(@"bake"),f,{field,noise});
                    }
                    if(!raisedPlateau && f.screen.z>=44.8f){
                        raisedPlateau=true;
                        field=texture(4096,4096,MTLPixelFormatRGBA16Float);
                        run(cmd,kernel(@"aerial"),f,{field,noise});
                    }
                    if(f.screen.z<=26.f&&!cliff){
                        cliff=texture(4608,8192,MTLPixelFormatRG16Unorm);
                        run(cmd,kernel(@"sculpt"),f,{cliff,noise});
                    }
                    meshScene(cmd,f);
                    run(cmd,landscape,f,{scene,noise,buffer,field,shadow,cliff?cliff:field,drift?drift:noise,wind?wind:noise,linerShadow,mist?mist:noise,clouds?clouds:noise,shelf?shelf:noise});
                    if(f.screen.z<35.f)glow(cmd,lightPass,scene,worklights,nwork,f,wind?wind:noise,noise);
                }
                f.jitter.x=k;
                run(cmd,add,f,{accum,scene});
                // Keep long multisample passes in short batches on shared GPUs.
                if((k+1)%4==0 && k+1<ns){
                    [cmd commit];[cmd waitUntilCompleted];
                    if(cmd.status!=MTLCommandBufferStatusCompleted){NSLog(@"%@",cmd.error);exit(3);}
                    cmd=[cmdQueue commandBuffer];
                }
            }
            auto src=accum;
            for(auto level:blur){run(cmd,reduce,f,{level,src});src=level;}
            if(t>64.f && t<69.f)f=camera(t,W,H,0,0,ns);
            run(cmd,film,f,{rgb,accum,blur[0],blur[1],blur[2],blur[3],blur[4],blur[5],noise});
            auto copy=[cmd blitCommandEncoder];
            [copy copyFromTexture:rgb sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:size(W,H) toBuffer:readout destinationOffset:0 destinationBytesPerRow:W*4 destinationBytesPerImage:W*H*4];
            [copy endEncoding];[cmd commit];[cmd waitUntilCompleted];
            if(cmd.status!=MTLCommandBufferStatusCompleted){NSLog(@"%@",cmd.error);exit(3);}
            if(fwrite(readout.contents,1,W*H*4,stdout)!=(size_t)(W*H*4))exit(4);
        }
    }
};
int main(int argc,char **argv){
    if(argc==2 && string(argv[1])=="--lights"){
        puts("id,x,y,z,group,family,detection");
        auto lamps=emitters();
        int i=0;
        for(auto l:lamps)printf("%d,%.8f,%.8f,%.8f,%d,%d,%d\n",i++,l.p.x,l.p.y,l.p.z,int(l.spec.z),l.spec.z>1.5f?l.kind:int(l.spec.z),l.observed);
        return 0;
    }
    if(argc<5){fprintf(stderr,"render width height samples <seconds...> OR width height samples --range firstFrame count step\n");return 1;}
    @autoreleasepool{
        int w=atoi(argv[1]),h=atoi(argv[2]),ns=atoi(argv[3]);
        Studio movie(w,h);
        vector<float> times;
        if(string(argv[4])=="--range" && argc==8){
            for(int i=0;i<atoi(argv[6]);i++)times.push_back((atoi(argv[5])+i*atoi(argv[7]))/24.f);
        }else for(int i=4;i<argc;i++)times.push_back(atof(argv[i]));
        auto start=chrono::steady_clock::now();
        for(int i=0;i<times.size();i++){
            movie.render(times[i],ns);
            double elapsed=chrono::duration<double>(chrono::steady_clock::now()-start).count();
            if(i%24==0 || i+1==times.size())fprintf(stderr,"%d/%zu  t%.3f   %.2fs   %.2f fps\n",i+1,times.size(),times[i],elapsed,(i+1)/elapsed);
        }
    }
}
