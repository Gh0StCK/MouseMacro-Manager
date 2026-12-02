'use strict';
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {pathToFileURL} = require('node:url');
const {spawnSync} = require('node:child_process');
const roots = [process.env.ProgramFiles, process.env['ProgramFiles(x86)'], process.env.LOCALAPPDATA].filter(Boolean);
const browser = roots.flatMap(root => [
  path.join(root,'Google','Chrome','Application','chrome.exe'),
  path.join(root,'Microsoft','Edge','Application','msedge.exe')
]).find(file => fs.existsSync(file));
if (!browser) throw Error('No installed Chromium browser available for layout checks');
const html = fs.readFileSync('web/index.html','utf8')
  .replace('<link rel="stylesheet" href="styles.css">',()=>'<style>'+fs.readFileSync('web/styles.css','utf8')+'</style>')
  .replace('<script src="app.js"></script>',()=>'<script>'+fs.readFileSync('web/app.js','utf8').replace(/<\/script/gi,'<\\/script')+'</script>');
function checkLayout() {
  const frame = document.createElement('iframe');
  frame.style.cssText = 'border:0;width:1100px;height:600px;display:block';
  frame.onload = () => {
    try {
      const win = frame.contentWindow, doc = win.document;
      const assert = (ok,msg) => {if(!ok)throw Error(msg);};
      const state = {macros:[{id:7,name:'Очень длинное название макроса / very long macro name',key:'^!+F12',count:24,repeat:5}],
        selected:7,steps:Array.from({length:24},(_,i)=>({n:i+1,type:i===7?'wait_image':'click',detail:'Left button: X=12345 Y=-12345 / длинное описание',delay:250})),
        rows:[1,3],canUndo:false,recording:false,playing:false,status:'Очень длинное сообщение состояния '.repeat(7),version:'0.1.0-preview.18',dataKey:'layout'};
      win.eval('S='+JSON.stringify(state)+';selection=[1,3];render();');
      for(const lang of ['ru','en']){
        for(const [width,height] of [[1100,600],[850,480],[680,400],[550,320]]){
          frame.style.width=width+'px';frame.style.height=height+'px';
          win.eval("applyInterfaceLanguage("+JSON.stringify(lang)+");render();");
          const tag=lang+' '+width+'x'+height;
          assert(doc.documentElement.lang===lang,tag+' language');
          assert(doc.documentElement.scrollWidth<=width+2,tag+' root horizontal overflow');
          const footer=doc.querySelector('.footer').getBoundingClientRect();
          assert(footer.bottom<=height+2&&footer.left>=-1&&footer.right<=width+2,tag+' footer outside window');
          for(const panel of doc.querySelectorAll('.workspace,.leftpanel,.rightpanel,.toolbar')){
            assert(panel.scrollWidth<=panel.clientWidth+2,tag+' horizontal overflow in '+panel.className);
          }
          for(const button of doc.querySelectorAll('button')){
            if(!button.getClientRects().length)continue;
            assert(button.scrollWidth<=button.clientWidth+2,tag+' clipped button: '+button.textContent);
          }
          assert(doc.querySelectorAll('#step-list tr').length===24,tag+' rows');
          assert(doc.querySelector('#step-title').title.includes(state.macros[0].name),tag+' long-name tooltip');
          assert(doc.querySelector('[data-action="moveUp"]').disabled,tag+' multi-selection move disabled');
          assert(!doc.querySelector('[data-action="delay"]').disabled,tag+' bulk delay enabled');
          assert(doc.querySelector('[data-action="undoStep"]').disabled,tag+' undo disabled');
          assert(doc.querySelector('#duration').textContent.includes('≈'),tag+' nominal duration');
          assert(doc.querySelector('#step-counter').textContent.includes(lang==='en'?'Selected: 2':'Выделено: 2'),tag+' selection count');
          assert(win.getComputedStyle(doc.querySelector('#step-list')).fontSize==='13px',tag+' table type size');
          doc.querySelector('#record').focus();
          win.eval("openModal('Test dialog','<p>'+('Long information. '.repeat(200))+'</p>',null,{noOK:true});");
          const modal=doc.querySelector('#modal').getBoundingClientRect();
          assert(modal.width<=width&&modal.height<=height,tag+' dialog outside window');
          win.eval('closeModal();');
          assert(doc.activeElement===doc.querySelector('#record'),tag+' focus restoration');
        }
      }
      win.eval("S.playing=true;activityState={mode:'playing',name:'Running macro',step:12,steps:24,repeat:2,repeats:5};render();");
      assert(!doc.querySelector('#activity').hidden,'playback progress missing');
      assert(doc.querySelector('#activity-progress').value===35,'playback progress value');
      assert(doc.querySelector('#record').disabled,'record must be disabled during playback');
      win.eval("S.playing=false;S.recording=true;activityState={mode:'recording',name:'Recording macro',count:9};render();");
      assert(doc.querySelector('#activity-detail').textContent==='Recorded: 9','recording count');
      assert(!doc.querySelector('#record-cancel').hidden&&!doc.querySelector('#record').disabled,'record controls');
      win.eval("S.recording=false;selection=S.steps.map(s=>s.n);render();");
      assert(doc.querySelector('[data-action="selectAll"]').textContent==='Clear selection','clear selection label');
      document.documentElement.dataset.result='pass';
      document.querySelector('#result').textContent='8 desktop viewport/language combinations, dialogs, activity and control states passed';
    }catch(error){
      document.documentElement.dataset.result='fail';
      document.querySelector('#result').textContent=String(error.stack||error);
    }
    frame.remove();
  };
  frame.srcdoc=window.testMarkup;
  document.body.appendChild(frame);
}
const temp = fs.mkdtempSync(path.join(os.tmpdir(),'mousemacro-layout-'));
try {
  const file=path.join(temp,'layout.html');
  const source='<!doctype html><meta charset="utf-8"><pre id="result">pending</pre><script>window.testMarkup='+
    JSON.stringify(html).replace(/</g,'\\u003c')+';('+checkLayout.toString()+')();</script>';
  fs.writeFileSync(file,source,'utf8');
  const run=spawnSync(browser,['--headless=new','--disable-gpu','--no-first-run','--no-default-browser-check',
    '--disable-background-networking','--disable-component-update','--user-data-dir='+path.join(temp,'profile'),
    '--dump-dom','--virtual-time-budget=3000',pathToFileURL(file).href],
    {encoding:'utf8',timeout:60000,maxBuffer:8*1024*1024,windowsHide:true});
  if(run.error)throw run.error;
  const output=run.stdout||'';
  const details=output.match(/<pre id="result">([\s\S]*?)<\/pre>/)?.[1]||'No browser test output';
  if(run.status!==0||!output.includes('data-result="pass"'))throw Error(details+'\n'+(run.stderr||'').slice(-2000));
  console.log(details);
}finally{
  try{fs.rmSync(temp,{recursive:true,force:true,maxRetries:3,retryDelay:100});}catch(error){console.warn('Could not remove temporary browser profile:',error.message);}
}
