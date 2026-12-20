import * as pc from 'playcanvas';
import torus from './torus.wgsl?raw';
import shoal from './shoal.wgsl?raw';
import disc from './disc.wgsl?raw';
const readWGSL=torus.replace('fn getCenter()', 'fn torusCenter()')+'\n'+shoal+'\n'+disc;
const canvas=document.querySelector('canvas'), status=document.querySelector('output');
const [speed,twist]=document.querySelectorAll('input');
const count=document.querySelector('#count');
async function start(){
 const device=await pc.createGraphicsDevice(canvas,{deviceTypes:['webgpu'],antialias:false});
 if(!device.isWebGPU) throw Error('WebGPU required. Try Chrome or Edge with hardware acceleration.');
 const app=new pc.Application(canvas,{graphicsDevice:device});
 device.maxPixelRatio=Math.min(devicePixelRatio,1.5);
 app.setCanvasFillMode(pc.FILLMODE_FILL_WINDOW);
 app.setCanvasResolution(pc.RESOLUTION_AUTO);
 const redraw=()=>{app.renderNextFrame=true}; window.onresize=()=>{app.resizeCanvas();redraw()};
 app.scene.gsplat.renderer=pc.GSPLAT_RENDERER_RASTER_GPU_SORT;
 const camera=new pc.Entity('Orbit');
 camera.addComponent('camera',{clearColor:new pc.Color(.018,.026,.054),fov:44});
 app.root.addChild(camera);
 let yaw=.12,pitch=.21,distance=8.6;
 canvas.onpointerdown=e=>{if(active(orbit))orbit.click();canvas.setPointerCapture(e.pointerId)};
 canvas.onpointermove=e=>{
  if(canvas.hasPointerCapture(e.pointerId)){
   redraw();yaw-=e.movementX*.007;
   pitch=pc.math.clamp(pitch+e.movementY*.007,-1.54,1.54);
  }
 };
 canvas.onwheel=e=>{redraw();distance=pc.math.clamp(distance*Math.exp(e.deltaY*.001),2,18)};
 const format=new pc.GSplatFormat(device,[{name:'seed',format:pc.PIXELFORMAT_RGBA32F}],{readWGSL});
 const field=new pc.GSplatContainer(device,1000000,format);
 const tex=field.getTexture('seed'), data=tex.lock();
 let state=145;
 const rand=()=>((state=Math.imul(1664525,state)+1013904223>>>0)/4294967296);
 for(let i=0;i<1000000;i++){
  data[i*4]=rand()*Math.PI*2;
  data[i*4+1]=(i%5)*Math.PI*.4+(rand()-.5)*.22;
  data[i*4+2]=rand()+rand()-1;
  data[i*4+3]=rand();
 }
 tex.unlock();
 field.aabb=new pc.BoundingBox(new pc.Vec3(),new pc.Vec3(6,6,6));
 count.onchange=()=>field.update(Number(count.value));
 count.onchange();
 const entity=new pc.Entity('Flow');
 entity.addComponent('gsplat',{resource:field});
 app.root.addChild(entity);

 let t=0, opticalTime=0, frames=0, last=performance.now();
 const motion=document.querySelector('#motion'), sh=document.querySelector('#sh');
 const scene=document.querySelector('#scene');
 const active=button=>button.getAttribute('aria-pressed')==='true';
 const orbit=document.querySelector('#orbit');
 let orbitPhase=0;
 const cd=()=>scene.selectedIndex===2;
 function setButton(button,on){
  button.setAttribute('aria-pressed',String(on));
  const name=button===motion?(cd()?'Warp':'Geometry'):'SH';
  button.textContent=button===orbit?'Orbit · '+(on?'on':'off'):name+(on?' · moving':' · frozen');
  redraw();
 }
 const [panel,shape,amount,noise,strength,freq,rate]=['panel','shape','amount','noise','strength','freq','rate'].map(id=>document.getElementById(id));
 panel.open=innerWidth>1050;
 let noiseTime=0, phase=0;
 function display(input){
  input.previousElementSibling.textContent=input.value+([amount,strength].includes(input)?'%':'');
 }
 function hold(){

  setButton(motion,false);
  motion.textContent='Warp · held';
  phase=Math.acos(1-Number(amount.value)/50);
  display(amount);
 }
 motion.onclick=()=>{
  if(!cd()){setButton(motion,!active(motion));return}
  if(active(motion)){hold();return}

  setButton(motion,true);
 };
 shape.onchange=redraw;
 amount.oninput=hold;
 for(const input of [strength,freq,rate]){
  input.oninput=()=>{display(input);redraw()};
  display(input);
 }
 noise.onchange=()=>{freq.parentElement.hidden=!!noise.selectedIndex;redraw()};
 sh.onclick=()=>setButton(sh,!active(sh));
 orbit.onclick=()=>{
  if(!active(orbit))orbitPhase=Math.atan2(pitch,yaw);
  setButton(orbit,!active(orbit));
 };
 scene.onchange=()=>{
  sh.hidden=scene.selectedIndex===1;
  document.querySelector('#effect span').textContent=sh.hidden?'Twist':'SH strength';
  twist.max=sh.hidden?2:1;
  twist.value=1;
  t=opticalTime=0;
  panel.hidden=!cd(); amount.value=0; phase=0; display(amount);
  orbitPhase=0.64;
  yaw=cd()?0.5:0.12;
  pitch=cd()?0.36:0.21;
  distance=cd()?9.45:8.6;
  setButton(orbit,cd());
  setButton(motion,cd() || sh.hidden);
  setButton(sh,scene.selectedIndex===0);
 };
 scene.onchange();
 twist.oninput=redraw;
 count.oninput=redraw;
 app.autoRender=false;
 redraw();
 app.on('update',dt=>{
  const moving=active(motion), shifting=!sh.hidden && active(sh) && Number(twist.value)>0;
  const step=dt*Number(speed.value);
  if(active(orbit)){
   orbitPhase+=step*.42;
   yaw=.62*Math.cos(orbitPhase);
   pitch=.61*Math.sin(orbitPhase);
  }
  if(moving){
   t+=step;
   if(cd()){
    phase+=step*0.92;
    const percent=Math.round(50-50*Math.cos(phase));
    if(Number(amount.value)!==percent){amount.value=percent;display(amount)}
   }
  }
  const noisy=cd() && Number(strength.value)>0 && Number(rate.value)>0;
  if(noisy)noiseTime+=dt*Number(rate.value);
  if(shifting)opticalTime+=step;
  const playing=noisy || (moving||shifting||active(orbit))&&step>0;
  if(playing)redraw();
  if(app.renderNextFrame){
   const radius=distance*Math.max(1,1.1*innerHeight/innerWidth);
   const d=radius*Math.cos(pitch);
   camera.setPosition(d*Math.sin(yaw),radius*Math.sin(pitch),d*Math.cos(yaw));
   camera.lookAt(0,0,0);
   const eye=camera.getPosition();
   entity.gsplat.setParameter('warp',[shape.selectedIndex,Number(amount.value)/100,t]);
   entity.gsplat.setParameter('chaos',[Number(strength.value)/100,Number(freq.value),noiseTime,noise.selectedIndex]);
   entity.gsplat.setParameter('eye',[eye.x,eye.y,eye.z]);
   entity.gsplat.setParameter('flowParams',[t,Number(twist.value),Math.sqrt(100000/Number(count.value))]);
   entity.gsplat.setParameter('optics',[opticalTime,Number(twist.value),scene.selectedIndex]);
   frames++;
  }
  const now=performance.now();
  if(now-last>500){
   status.textContent=!playing?'WebGPU / paused':'WebGPU / '+(1000*frames/(now-last)).toFixed(1)+' fps';
   last=now;frames=0;
  }
 });
 app.start();
}
start().catch(e=>{status.textContent=e.message;console.error(e)});
