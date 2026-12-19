'use strict';
// A comparative Node/DOM-harness benchmark, not a WebView2 or OS benchmark.
// Run: node tests/benchmark_interface.js <published Git ref>
// Alternate base and candidate on this machine; report without a hard CI gate.
const fs=require('node:fs'),vm=require('node:vm'),cp=require('node:child_process'),{performance}=require('node:perf_hooks');
const base=process.argv[2];
if(!base)throw Error('Provide the published baseline Git ref (commit or branch).');
function harness(src){
 const nodes=new Map();
 function element(s){if(!nodes.has(s))nodes.set(s,{textContent:'',innerHTML:'',value:'',dataset:{},style:{},classList:{toggle(){},add(){},remove(){},contains(){return false;}},addEventListener(){},querySelectorAll(){return[]},setAttribute(){}});return nodes.get(s)}
 const document={body:{},documentElement:{lang:'ru'},createTreeWalker(){return{nextNode(){return null}}},getElementById:id=>element('#'+id),querySelector:element,querySelectorAll(){return[]},addEventListener(){}};
 const ctx=vm.createContext({document,window:{addEventListener(){}},NodeFilter:{SHOW_TEXT:4},setTimeout(){},clearTimeout(){},console});
 vm.runInContext(src,ctx);const run=code=>vm.runInContext(code,ctx);
 run(`S={type:'state',dataKey:'bench',selected:1,selectedProfile:1,language:'en',profiles:[{id:1,name:'Common',enabled:true}],macros:Array.from({length:400},(_,i)=>({id:i+1,name:'Macro '+i,key:['','^','!','+','^!','^+','!+','^!+'][Math.floor(i/50)]+(i%50<24?'F'+(i%50+1):String.fromCharCode(65+i%50-24)),profileId:1,count:i===0?10000:1,repeat:1})),steps:Array.from({length:10000},(_,i)=>({n:i+1,type:'click',detail:'Click '+i,delay:1})),rows:[1],playing:false,recording:false};acceptWebState(S)`);
 return run;
}
const sources={published:cp.execFileSync('git',['show',base+':web/app.js'],{encoding:'utf8'}),candidate:fs.readFileSync('web/app.js','utf8')};
const H=Object.fromEntries(Object.entries(sources).map(([k,v])=>[k,harness(v)]));let data={};for(const k of Object.keys(H)) data[k]={full:[],select:[]};
for(let i=-5;i<40;i++){const keys=Object.keys(H);if(i%2===0)keys.reverse();for(const k of keys){const h=H[k];for(const [kind,action] of [['full',`S.dataKey='full-${i}';render()`],['select',`S.rows=[${i+10}];selection=S.rows;render()`]]){const start=performance.now();h(action);const d=performance.now()-start;if(i>=0)data[k][kind].push(d)}}}
const stat=a=>{a.sort((x,y)=>x-y);return{median:+a[Math.floor(a.length/2)].toFixed(2),p95:+a[Math.ceil(a.length*.95)-1].toFixed(2)}}
console.log('Node renderer harness; 400 macros, 10,000 steps, 40 samples per operation.');
for(const [k,v] of Object.entries(data))console.log(k,JSON.stringify({full_ms:stat(v.full),select_ms:stat(v.select)}));
