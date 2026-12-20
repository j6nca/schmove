const {PNG}=require('pngjs'),fs=require('fs')
function read(n){let a=PNG.sync.read(fs.readFileSync('project/assets/sprites/'+n+'.png'));let xy=[];for(let y=0;y<32;y++)for(let x=0;x<32;x++)if(a.data[(y*128+x)*4+3])xy.push([x,y]); console.log(n, ...[0,1].map(i=>[Math.min(...xy.map(p=>p[i])),Math.max(...xy.map(p=>p[i]))]));return a}
const boy=read('player'),slime=read('satchel')
// Run from the repository root with pngjs installed. --layers exports the Godot art.
const layers=process.argv.includes('--layers')
let w,h,buf,seed=45,ox=0,oy=0
function layer(name){
 if(!layers)return
 const out=new PNG({width:w,height:h})
 buf.forEach((c,i)=>out.data.writeUInt32BE(c?parseInt(c+'ff',16):0,i*4))
 fs.writeFileSync('project/assets/undergrowth/'+name+'.png',PNG.sync.write(out))
 buf.fill(null)
}
function canvas(W,H,c){w=W;h=H;buf=Array(w*h).fill(c)}
function save(name,k){let o=new PNG({width:w*k,height:h*k});for(let y=0;y<h*k;y++)for(let x=0;x<w*k;x++)o.data.writeUInt32BE(parseInt(buf[Math.floor(y/k)*w+Math.floor(x/k)]+'ff',16),4*(y*w*k+x));fs.writeFileSync(__dirname+'/'+name+'.png',PNG.sync.write(o))}
function rng(n){seed=(seed*16807)%2147483647;return Math.floor(n*seed/2147483647)}
function box(x,y,a,b,c){x+=ox;y+=oy;for(let j=Math.max(0,y);j<Math.min(y+b,h);j++)for(let i=Math.max(0,x);i<Math.min(x+a,w);i++)buf[j*w+i]=c}
function dot(x,y,c){box(x,y,1,1,c)}
function actor(a,x,y){for(let j=0;j<32;j++)for(let i=0;i<32;i++){let off=(128*j+i)*4;if(a.data[off+3])dot(x+i-16,y+j-(a===boy?24:19),a.data.subarray(off,off+3).toString('hex'))}}
const ink='202037',lo='30304a',soil='493852',clay='765064',jade='245956',leaf='418150',mid='79b94c',lit='bfdf59',gold='ffca57',white='fff5cc'
const pal={i:ink,d:jade,g:leaf,m:mid,l:lit,w:white,y:gold,r:'e45243',p:'a23b51',o:'ff9160',b:'d99e79',s:'a9d4ba'}
function stamp(x,y,rows){rows=rows.split('/');rows.forEach((r,j)=>[...r].forEach((p,i)=>{if(pal[p])dot(x+i,y-rows.length+j,pal[p])}))}
const grass='......l/..l...m/...m.m....l/...m.m...m./l..gm...m../.m.gm..mg../..mgmgmg.../...gggg....'
const flower='...ww.../.wwwwww./.wwyyww./..wyyw../..w..w../...g..../...g..../...g.mm./...gmm../ll.gm.../.mmg..../..gg..../...g....'
const shroom='....iiii..../...iorrri.../..iowwrrpi../.iorwwrrwpi./.irrrrrrppi./irrwrrpppppi/ippppppppppi/.iiibbbiii../....bwwi..../....bwwi..../...ibwwwi...'
const bug='....iiiii..../..iirroori.../.irrirrriri.i/irrirririili./irrrrrriiwii./iprirrriiiii./.iiiiiiiiii../..i..i..i....'
const sprout='........lll/.......lmmm/......lmmg./ll....mmg../.mm..ggg.../..mg.g...../...ggg...../....g......'
function oval(x,y,a,b,c){for(let j=-b;j<=b;j++){let n=Math.round(a*Math.sqrt(1-j*j/(b*b)));box(x-n,y+j,2*n+1,1,c)}}
function blade(x,y,dx,len,wid,c){for(let i=0;i<len;i++){let f=i/len;let n=Math.ceil(wid*(1-f*f));box(x+Math.round(dx*f*f)-Math.floor(n/2),y-i,n,1,c)}}
function tree(x,y,c){
 for(let j=0;j<75;j++){let a=Math.round(3*Math.sin(j/11));box(x+a-5,y-j,10+Math.max(0,10-j),1,c);if(j>32){box(x-4-(j-32),y-j,6,1,c);box(x+Math.round((j-32)*.8),y-j,5,1,c)}}
 for(let [a,b,r] of [[-28,66,16],[27,67,16],[-14,75,17],[9,76,21],[-4,87,13],[38,63,8],[-39,61,10],[0,64,24]])oval(x+a,y-b,r,Math.round(r*.65),c)
}
function vine(x,y,n){box(x,y,1,n,jade);for(let j=3;j<n;j+=5){let side=j%2?1:-1;box(x+side-1,y+j,3,2,leaf);dot(x+2*side,y+j+2,mid)}}
function tile(x,y,a,b){
 box(x,y,a,b,ink);box(x+2,y+3,a-4,b-5,lo)
 for(let i=0;i<a*b/94;i++){let u=x+3+rng(a-10),v=y+6+rng(b-12);let c=rng(4)?soil:ink;box(u,v,4,2,c);box(u+1,v-1,4,2,c);if(!rng(4))box(u+1,v-1,2,1,clay)}
 for(let i=0;i<a;){let n=Math.min(a-i,3+rng(6)),t=5+rng(5);box(x+i,y,n,t+2,ink);box(x+i,y,n,t,jade);box(x+i,y,n,t-2,leaf);box(x+i,y,n,2+rng(3),mid);box(x+i,y,n,1+rng(2),lit);i+=n}
 for(let i=1;i<a-2;i+=4+rng(6)){box(x+i,y-1,2,1,lit);if(!rng(3))dot(x+i+1,y-2,mid)}
}
canvas(320,180,'86cebd')
if(layers){ox=80;oy=60;canvas(480,300,'86cebd')}
box(-80,38,480,48,'a3d9bb');box(-80,68,480,180,'c5e2b3')
oval(127,40,18,18,'fff0af')
for(let [x,y,a] of [[36,27,40],[49,24,15],[98,48,24],[123,50,9],[256,31,27],[269,29,7]])box(x,y,a,2,'d7edc3')
tree(207,118,'64b4a3')
layer('sky')
for(let [y,c,len] of [[125,'509d91',68],[152,'357e7b',97],[184,'265661',100]]){box(-80,y,480,180,c);for(let i=-10;i<345;i+=6+rng(11))blade(i,y,20-rng(45),15+rng(len),6+rng(12),c)}
layer('meadow')
for(let [x,dx,l] of [[2,29,153],[18,-32,121],[304,-38,160],[295,40,145],[330,-10,180]])blade(x,160,dx,l,18,'234857')
if(layers){
 for(let x of [-64,-44,-22,348,371,385])blade(x,190,x<0?28:-28,144,30,'234857')
 layer('blades')
 box(-80,129,82,120,lo);box(-80,129,82,2,lit)
 box(326,88,74,160,lo);box(326,88,74,2,lit)
 for(let [x,y,a] of [[-6,191,110],[147,194,69],[255,191,74]])box(x,y,a,58,lo)
}
for(let i=0;i<46;i++){let x=rng(320),y=rng(128);if(layers){rng(9);continue}dot(x,y,white);if(!rng(9)){box(x-1,y,3,1,white);box(x,y-1,1,3,white)}}
tile(-6,129,110,65);tile(147,111,69,86);tile(255,88,74,105)
for(let [x,y,l] of [[94,136,24],[87,136,12],[155,117,33],[209,117,18],[265,94,20],[273,94,10]])vine(x,y,l)
if(layers){
 // Mirror interior pixels into the camera overscan, excluding the end caps.
 for(const [left,top,right,bottom] of [[-6,129,104,194],[147,111,216,197],[255,88,329,193]]){
  for(let y=top-2;y<240;y++)for(let x=left<0?-80:left;x<(right>320?400:right);x++){
   const sx=x<0?-x:x>=320?638-x:x
   const sy=y>=bottom-4?2*(bottom-5)-y:y
   buf[(y+oy)*w+x+ox]=buf[(sy+oy)*w+sx+ox]
  }
 }
 layer('banks')
 for(let i=-80;i<410;i+=8+rng(11))blade(i,184,10-rng(21),8+rng(20),7,ink)
 box(-80,184,480,56,ink)
 layer('foreground')
 ox=oy=0
 for(let [name,art] of Object.entries({grass,sprout,flower,shroom,bug})){
  canvas(16,16,null);stamp(0,16,art);layer(name)
 }
 process.exit(0)
}
for(let [x,y,s] of [[3,129,grass],[14,129,shroom],[27,129,grass],[36,129,flower],[45,129,sprout],[151,111,grass],[190,111,flower],[199,111,grass],[262,88,sprout],[294,88,shroom],[307,88,grass],[172,111,bug]])stamp(x,y,s)
for(let [x,y] of [[-1,0],[1,0],[0,-1],[0,1]]) for(let [a,u,v] of [[boy,78,24],[slime,64,19]]) for(let j=0;j<32;j++)for(let i=0;i<32;i++)if(a.data[(j*128+i)*4+3])dot(u+i-16+x,129+j-v+y,"31313e")
actor(boy,78,129);actor(slime,64,129)
for(let i=-5;i<340;i+=8+rng(11))blade(i,184,10-rng(21),8+rng(20),7,ink)
save('garden',4)
canvas(218,64,'24243b')
for(let x=0;x<w;x+=8)for(let y=0;y<h;y+=8)dot(x,y,'43425b')
box(9,47,200,1,'54516a')
actor(boy,21,47);actor(slime,37,47)
for(let [x,s] of [[55,grass],[76,sprout],[98,flower],[118,shroom],[141,bug]])stamp(x,47,s)
tile(169,25,35,22);vine(196,32,19)
save('sprites',6)
