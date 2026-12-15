const apps = [
  ['文件','#507bf5','▰'],['邮件','#1598ec','✉'],['音乐','#f42c62','♫'],
  ['聊天','#36bc61','•••'],['笔记','#ffab17','≡'],['终端','#1f263d','›_'],
  ['照片','#f26541','✿'],['浏览器','#087ec6','◎'],['日历','#bc51c8','7'],['设置','#687288','⚙']
]
const tile = ([name,color,glyph]) => '<span class="tile live" style="--c:'+color+'">'+glyph+'</span>'
const $ = id => document.getElementById(id)
function setup(id) {
  const el = $(id)
  el.setAttribute('aria-hidden','true')
  el.innerHTML = '<div class="bar"><b>桌面　 文件　 编辑</b>'+
    (id==='after'?'<img src="icon.png?v=121" alt="">':'')+'◒　▰　10:24</div>'+
    '<div class="dock">'+apps.map(tile).join('')+'</div><div class="layer"></div>'+
    '<svg class="cursor" viewBox="0 0 24 28"><path d="M2 2L3 24L9 18L14 27L19 24L14 15L22 14Z" fill="#101322" stroke="white" stroke-width="2"/></svg>'
  return {layer:el.querySelector('.layer'),tiles:el.querySelectorAll('.dock .tile'),
    move(x,y){el.querySelector('.cursor').style.cssText='left:'+x+'%;top:'+y+'%'}}
}
const left=setup('before'), right=setup('after')
const targets=apps.slice(1,7)
const done='<div class="done">✓　已退出 6 个应用</div>'
function render(t){
  const n=Math.min(6,Math.floor(t/3)),phase=t%3
  const x=19.9+8.6*n
  left.tiles.forEach((el,i)=>el.classList.toggle('live',i===0||i>n))
  left.layer.innerHTML=n===6?done:phase?'<div class="menu" style="left:'+(x-10)+'%">'+targets[n][0]+'<br>选项　　 ›<br>隐藏<b>退出</b></div>':''
  left.move(n===6?75:x,phase===2?71:87)
  const count=Math.max(0,Math.min(6,(t-1)*2))
  const quit=Math.max(0,Math.min(6,(t-6)*2))
  right.tiles.forEach((el,i)=>el.classList.toggle('live',i===0||i>quit))
  right.layer.innerHTML=t===0?'':t>=9?done:'<div class="pop"><strong>EzQ　　 '+(t>6?'正在退出…':'已选 '+count+' 个应用')+'</strong>'+
    targets.map((app,i)=>'<div class="row" style="opacity:'+(i < quit ? 0.35 : 1)+'"><i class="'+(i<count?'on':'')+'">'+(i<count?'✓':'')+'</i>'+tile(app)+app[0]+'</div>').join('')+
    '<div class="go">'+(t>=6?'确认退出':'退出所选应用…')+'</div></div>'
  if(t===0)right.move(74,4)
  else if(t<5)right.move(56,22+Math.max(0,count-1)*7.5)
  else right.move(t>=7?84:74,t>=7?73:70)
}
let frame=0, timer
function play(){
  clearInterval(timer)
  $('pause').textContent='暂停'
  timer=setInterval(()=>{if(!document.hidden)render(frame=(frame+1)%23)},560)
}
function stop(){clearInterval(timer);timer=null;$('pause').textContent='播放'}
$('pause').onclick=()=>timer?stop():play()
$('restart').onclick=()=>{render(frame=0);play()}
if(matchMedia('(prefers-reduced-motion: reduce)').matches){render(frame=4);stop()}
else {render(0);play()}
