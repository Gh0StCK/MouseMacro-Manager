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
        selected:7,steps:Array.from({length:24},(_,i)=>({n:i+1,type:'click',detail:'Left button: X=12345 Y=-12345 / длинное описание',delay:250})),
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
          const header=doc.querySelector('.macro-detail').getBoundingClientRect();
          const name=doc.querySelector('#macro-detail-name').getBoundingClientRect();
          const edit=doc.querySelector('.edit-name').getBoundingClientRect();
          const key=doc.querySelector('#macro-detail-key').getBoundingClientRect();
          const repeat=doc.querySelector('#repeat').getBoundingClientRect();
          for(const rect of [name,edit,key,repeat]){
            assert(rect.width>0&&rect.height>0,tag+' missing macro control');
            assert(rect.left>=header.left-1&&rect.right<=header.right+1,tag+' macro header control overflow');
          }
          assert(edit.left>=name.right-1&&edit.left-name.right<=8,tag+' rename button separated from name');
          if(width===1100){
            assert(header.height<=60,tag+' macro header too tall: '+header.height);
            assert(Math.abs((key.top+key.bottom)-(repeat.top+repeat.bottom))<=4,tag+' key and repeat not aligned');
          }
          assert(doc.querySelectorAll('#step-list tr').length===24,tag+' rows');
          assert(doc.querySelector('#step-title').title.includes(state.macros[0].name),tag+' long-name tooltip');
          assert(doc.querySelector('[data-action="moveUp"]').disabled,tag+' multi-selection move disabled');
          assert(!doc.querySelector('[data-action="editStep"]').disabled,tag+' bulk delay enabled');
          assert(doc.querySelector('[data-action="undoStep"]').disabled,tag+' undo disabled');
          assert(doc.querySelector('#duration').textContent.includes('≈'),tag+' nominal duration');
          assert(doc.querySelector('#step-counter').textContent.includes(lang==='en'?'Selected: 2':'Выделено: 2'),tag+' selection count');
          assert(win.getComputedStyle(doc.querySelector('#step-list')).fontSize==='13px',tag+' table type size');
          doc.querySelector('#profile-select').focus();
          win.eval("openModal('Test dialog','<p>'+('Long information. '.repeat(200))+'</p>',null,{noOK:true});");
          const modal=doc.querySelector('#modal').getBoundingClientRect();
          assert(modal.width<=width&&modal.height<=height,tag+' dialog outside window');
          win.eval('closeModal();');
          assert(doc.activeElement===doc.querySelector('#profile-select'),tag+' focus restoration');
          win.eval("S.startMinimized=true;S.profileNotifications=true;settingsModal();");
          assert(doc.querySelector('#start-minimized').checked,tag+' stored startup preference');
          assert(doc.querySelector('#profile-notifications').checked,tag+' stored profile notification preference');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Notify when an application profile activates':'Уведомлять об активации профиля'),tag+' notification localization');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Start minimized to tray':'Запускать свёрнутым в трей'),tag+' settings localization');
          doc.querySelector('#start-minimized').checked=false;
          doc.querySelector('#profile-notifications').checked=false;
          doc.querySelector('#modal-cancel').click();
          win.eval('settingsModal()');
          assert(doc.querySelector('#start-minimized').checked&&doc.querySelector('#profile-notifications').checked,tag+' canceled settings must not change preferences');
          win.eval("window.testSettingsCall=null;window.savedCall=call;call=(...args)=>{window.testSettingsCall=args;}");
          doc.querySelector('#start-minimized').checked=false;
          doc.querySelector('#profile-notifications').checked=false;
          doc.querySelector('#modal-ok').click();
          assert(win.testSettingsCall[0]==='setAppSettings'&&win.testSettingsCall[1]==='0'&&win.testSettingsCall[2]==='0',tag+' settings save bridge');
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' wait for save acknowledgement');
          win.eval('call=window.savedCall;closeModal();S.startMinimized=false;S.profileNotifications=false;settingsModal();');
          assert(!doc.querySelector('#start-minimized').checked&&!doc.querySelector('#profile-notifications').checked,tag+' disabled preferences');
          win.eval('closeModal();');
        }
      }
      win.eval("S.playing=true;activityState={mode:'playing',name:'Running macro',step:12,steps:24,repeat:2,repeats:5};render();");
      assert(!doc.querySelector('#activity').hidden,'playback progress missing');
      assert(doc.querySelector('#activity-progress').value===35,'playback progress value');
      assert(doc.querySelector('#profile-select').disabled,'record must be disabled during playback');
      win.eval("S.playing=false;S.recording=true;activityState={mode:'recording',name:'Recording macro',count:9};render();");
      assert(doc.querySelector('#activity-detail').textContent==='Recorded: 9','recording count');
      assert(!doc.querySelector('[data-action="new"]')&&!doc.querySelector('[data-action="play"]'),'no manual recording or playback controls');
      win.eval("S.recording=false;selection=S.steps.map(s=>s.n);render();");
      assert(doc.querySelector('[data-action="selectAll"]').textContent==='Clear selection','clear selection label');
      win.eval("S.profiles=[{id:1,name:'',enabled:true},{id:2,name:'App A',enabled:true},{id:3,name:'App B',enabled:true}];S.selectedProfile=2;S.showCommon=true;S.macros=[{id:1,name:'Common macro',key:'F6',profileId:1,enabled:true,count:1,repeat:1},{id:2,name:'App macro',key:'F6',profileId:2,enabled:true,count:1,repeat:1},{id:3,name:'Other macro',key:'F6',profileId:3,enabled:true,count:1,repeat:1}];S.selected=2;S.dataKey='profiles';render();");
      assert(doc.querySelectorAll('#macro-list tr[data-id]').length===2,'profile filter');
      assert(doc.querySelector('#macro-list').textContent.includes('Common priority'),'common priority indicator');
      win.eval("S.showCommon=false;render()");
      assert(doc.querySelectorAll('#macro-list tr[data-id]').length===1,'hide common');
      win.eval("S.showCommon=true;manageProfilesModal()");
      assert(doc.querySelector('#manage-profile').options.length===3,'profile manager list');
      assert(doc.querySelector('#profile-edit').disabled===false,'profile edit available');
      win.eval('closeModal();');
      win.eval("S.showCommon=true;S.selectedProfile=2;S.selected=2;render();chooseMacro(1);chooseMacro(2,true);");
      assert(doc.querySelectorAll('#macro-list tr.selected').length===2,'multi macro selection');
      assert(doc.querySelector('#single-editor').hidden&&!doc.querySelector('#group-editor').hidden,'group editor scope');
      assert(doc.querySelector('[data-action="editStep"]').disabled,'group step editing disabled');
      assert(!doc.querySelector('[data-action="transferProfile"]').disabled,'group transfer enabled');
      win.eval("changeMacroSelection([])");
      assert(doc.querySelectorAll('#macro-list tr.selected').length===1,'keep one macro selected');
      win.eval("chooseMacro(1);chooseMacro(2,false,true)");
      assert(doc.querySelectorAll('#macro-list tr.selected').length===2,'shift macro selection');
      const macroCheck=doc.querySelector('#macro-list tr[data-id]');
      assert(!doc.querySelector('#macro-list input[type="checkbox"]'),'macro checkboxes removed');
      win.eval("changeMacroSelection([])");
      macroCheck.dispatchEvent(new win.KeyboardEvent('keydown',{key:'a',ctrlKey:true,bubbles:true,cancelable:true}));
      assert(doc.querySelectorAll('#macro-list tr.selected').length===2,'Ctrl+A from macro row');
      macroCheck.dispatchEvent(new win.KeyboardEvent('keydown',{key:'a',ctrlKey:true,bubbles:true,cancelable:true}));
      assert(doc.querySelectorAll('#macro-list tr.selected').length===2,'repeated Ctrl+A retains selection');
      const actions=selector=>Array.from(doc.querySelectorAll(selector+' [data-action]')).map(b=>b.dataset.action).join(',');
      assert(actions('#menu-macro')===actions('#macro-context'),'macro menus share command list');
      assert(actions('#menu-service')===actions('#step-context'),'step menus share command list');
      win.eval('transferModal()');
      const mode=doc.querySelector('#transfer-mode'),target=doc.querySelector('#transfer-profile');
      assert(mode.options.length===2&&target.options.length===3,'copy to same or other profile');
      mode.value='move';mode.dispatchEvent(new win.Event('change'));
      assert(target.options.length===1&&target.value==='3','move excludes source profiles');
      win.eval('closeModal();');
      for(const cmd of ['play','new','delay','wait_image','macroMore','stepMore'])assert(!doc.querySelector('[data-action="'+cmd+'"]'),'removed command: '+cmd);
      assert(doc.querySelector('.step-order [data-action="moveUp"]').textContent==='↑','visible up arrow');
      assert(doc.querySelector('.step-order [data-action="moveDown"]').textContent==='↓','visible down arrow');
      assert(!doc.querySelector('.profilebar [data-action="pauseMacros"]'),'global pause no longer occupies profile bar');
      assert(!!doc.querySelector('#menu-file [data-action="pauseMacros"]'),'global pause in File menu');
      win.eval("S.paused=true;render()");
      assert(doc.querySelector('#active-profile').classList.contains('paused'),'persistent pause indication');
      win.eval("S.paused=false;S.editorActive=false;S.activeProfile=3;S.selectedProfile=2;render()");
      assert(doc.querySelector('#active-profile').textContent.startsWith('Runtime profile: '),'runtime profile indicator independent of editor');
      assert(doc.querySelector('#profile-select').value==='2','runtime state must not change editor selection');
      win.eval("S.activeProfile=0;render();profileForm(2)");
      assert(doc.querySelector('#modal-content').textContent.includes('actual game process'),'game EXE guidance');
      win.eval('closeModal();');
      win.eval("openModal('Selection test','<label for=\"drag-input\">Delay</label><input id=\"drag-input\" type=\"text\" value=\"12345\"><input id=\"drag-number\" type=\"number\" value=\"100\">',()=>{});");
      const backdrop=doc.querySelector('#overlay'),input=doc.querySelector('#drag-input'),number=doc.querySelector('#drag-number');
      input.focus();input.setSelectionRange(0,5);
      input.dispatchEvent(new win.MouseEvent('mousedown',{bubbles:true,button:0}));
      backdrop.dispatchEvent(new win.MouseEvent('mouseup',{bubbles:true,button:0}));
      backdrop.dispatchEvent(new win.MouseEvent('click',{bubbles:true,button:0}));
      assert(backdrop.classList.contains('visible'),'drag ending outside modal must not dismiss');
      assert(input.value==='12345'&&input.selectionStart===0&&input.selectionEnd===5,'editable text selection retained');
      assert(win.getComputedStyle(input).userSelect==='text'&&win.getComputedStyle(number).userSelect==='text','native field selection enabled');
      for(const selector of ['#modal-title','#modal-content label','#macro-list','#step-list','#modal-ok']){
        assert(win.getComputedStyle(doc.querySelector(selector)).userSelect==='none','static text selectable: '+selector);
      }
      backdrop.click();
      assert(backdrop.classList.contains('visible'),'backdrop click must not dismiss');
      doc.querySelector('#modal-cancel').click();
      assert(!backdrop.classList.contains('visible'),'Cancel must close dialog');
      win.eval("openModal('Escape test','<input type=\"text\">',()=>{});");
      backdrop.dispatchEvent(new win.KeyboardEvent('keydown',{key:'Escape',bubbles:true}));
      assert(!backdrop.classList.contains('visible'),'Escape must close dialog');
      win.eval("openModal('Close test','<input type=\"text\">',()=>{});");
      doc.querySelector('#close-modal').click();
      assert(!backdrop.classList.contains('visible'),'Close button must close dialog');
      win.eval("window.selectionTestSaved=false;openModal('Save test','<input type=\"text\">',()=>{window.selectionTestSaved=true;closeModal()});");
      doc.querySelector('#modal-ok').click();
      assert(win.selectionTestSaved&&!backdrop.classList.contains('visible'),'Save must still work');
      assert(!doc.querySelector('#macro-selection-line'),'redundant group selection counter removed');
      win.eval("openModal('Wheel test','<input id=\"wheel-number\" type=\"number\" value=\"100\"><input id=\"wheel-text\" type=\"text\">',()=>{});");
      const wheelNumber=doc.querySelector('#wheel-number'),wheelText=doc.querySelector('#wheel-text');
      const wheel=(target,ctrlKey=false)=>target.dispatchEvent(new win.WheelEvent('wheel',{deltaY:-100,ctrlKey,bubbles:true,cancelable:true}));
      wheelNumber.focus();
      assert(!wheel(wheelNumber)&&wheelNumber.value==='100','wheel must not change numeric field');
      assert(wheel(wheelText),'normal wheel scrolling allowed outside number fields');
      assert(!wheel(wheelText,true),'Ctrl+wheel zoom blocked');
      win.eval('closeModal();');
      win.eval("window.confirmCount=0;openModal('Duplicate confirmation','<p>Test</p>',()=>{window.confirmCount++});");
      const ok=doc.querySelector('#modal-ok');
      ok.dispatchEvent(new win.MouseEvent('click',{bubbles:true,detail:1}));
      ok.dispatchEvent(new win.MouseEvent('click',{bubbles:true,detail:2}));
      assert(win.confirmCount===1,'double click must not repeat confirmation');
      assert(!ok.dispatchEvent(new win.KeyboardEvent('keydown',{key:'Enter',repeat:true,bubbles:true,cancelable:true})),'held Enter must not repeatedly activate buttons');
      win.eval('closeModal();');
      win.eval("S.macros=[];S.selected=0;S.steps=[];S.dataKey='empty-ui';render()");
      assert(doc.querySelector('#macro-list').textContent.includes('Ctrl+Alt+R'),'empty list must describe actual recording shortcut');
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
