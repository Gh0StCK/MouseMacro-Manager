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
      function assertMacroToolbar(tag,scale=1){
        const toolbar=doc.querySelector('.macro-actions');
        const rect=toolbar.getBoundingClientRect();
        const buttons=[...toolbar.querySelectorAll('button')];
        assert(buttons.map(b=>b.dataset.action).join(',')==='transferProfile,toggleMacro,deleteMacro',tag+' original three toolbar actions');
        const [transfer,toggle,remove]=buttons;
        const expected=doc.documentElement.lang==='en'?'Copy / move':'Копировать / переместить';
        assert(transfer.textContent.trim()===expected&&transfer.querySelectorAll('svg').length===1,tag+' original transfer button and label');
        const range=doc.createRange();
        range.selectNodeContents(transfer.querySelector('span'));
        const labels=[...range.getClientRects()].filter(r=>r.width>0&&r.height>0);
        const positions=buttons.map(b=>b.getBoundingClientRect());
        const [copy,power,trash]=positions;
        assert(labels.length>0&&labels.every(r=>r.left>=copy.left-1&&r.right<=copy.right+1),tag+' full transfer label stays visible');
        assert(positions.every(b=>b.left>=rect.left-1&&b.right<=rect.right+1),tag+' toolbar stays in bounds');
        assert(positions.every(b=>Math.abs((b.top+b.bottom)-(copy.top+copy.bottom))<=3),tag+' toolbar stays on one row');
        assert(Math.abs(trash.left-power.right-6*scale)<=2&&power.left>=copy.right-1,tag+' icon controls remain adjacent');
        assert([power,trash].every(b=>b.width>=27.5*scale&&b.width<=32.5*scale&&b.height>=27.5*scale&&b.height<=32.5*scale),tag+' icon button size remains within 28–32 px');
        const font=parseFloat(win.getComputedStyle(transfer).fontSize);
        assert(font>=12&&font<=13,tag+' label stays readable');
        if(rect.width>=260*scale)assert(labels.length===1&&copy.height<=33*scale,tag+' ordinary widths keep the full label on one line');
      }
      const settingsIcon=doc.querySelector('button.icon-button[data-action="settings"] svg');
      const macroIcon=doc.querySelector('button.icon-button[data-action="macroSettings"] svg');
      assert(settingsIcon.innerHTML!==macroIcon.innerHTML,'global and macro settings must use distinct symbols');
      assert(macroIcon.parentElement.dataset.icon==='file-settings','macro settings icon identity');
      for(const scale of [1,1.25,1.5,2]){
        doc.documentElement.style.zoom=String(scale);
        assertMacroToolbar('zoom '+scale,scale);
        for(const icon of doc.querySelectorAll('button svg')){
          if(!icon.getClientRects().length)continue;
          const size=icon.closest('.edit-name')?16:20;
          const box=icon.viewBox.baseVal;
          const rect=icon.getBoundingClientRect();
          const bounds=icon.getBBox();
          assert(box.x===0&&box.y===0&&box.width===24&&box.height===24,'approved Lucide viewBox');
          assert(Math.abs(rect.width-size*scale)<.25&&Math.abs(rect.height-size*scale)<.25,'icon size at scale '+scale);
          assert(bounds.x>=1&&bounds.y>=1&&bounds.x+bounds.width<=23.001&&bounds.y+bounds.height<=23.001,'icon geometry clips stroke');
          assert(win.getComputedStyle(icon).strokeWidth==='2px','consistent base icon stroke');
        }
      }
      doc.documentElement.style.zoom='';
      const pauseButton=doc.querySelector('[data-action="pauseMacros"]');
      assert(win.getComputedStyle(pauseButton.querySelector('.icon-pause')).display!=='none'&&win.getComputedStyle(pauseButton.querySelector('.icon-resume')).display==='none','pause icon visible while running');
      win.eval('S.paused=true;render()');
      assert(win.getComputedStyle(pauseButton.querySelector('.icon-pause')).display==='none'&&win.getComputedStyle(pauseButton.querySelector('.icon-resume')).display!=='none','resume icon visible while paused');
      win.eval('S.paused=false;render()');
      for(const lang of ['ru','en']){
        for(const width of [1300,1100,950,850,780,720,681,680,550]){
          frame.style.width=width+'px';
          win.eval("applyInterfaceLanguage("+JSON.stringify(lang)+");render();");
          for(const scale of [1,1.25,1.5,2]){
            doc.documentElement.style.zoom=String(scale);
            assertMacroToolbar(lang+' '+width+' zoom '+scale,scale);
          }
          doc.documentElement.style.zoom='';
        }
        for(const [width,height] of [[1100,600],[850,480],[680,400],[550,320]]){
          frame.style.width=width+'px';frame.style.height=height+'px';
          win.eval("applyInterfaceLanguage("+JSON.stringify(lang)+");render();");
          const tag=lang+' '+width+'x'+height;
          for(const scale of [1,1.25,1.5,2]){
            doc.documentElement.style.zoom=String(scale);
            assertMacroToolbar(tag+' zoom '+scale,scale);
          }
          doc.documentElement.style.zoom='';
          assert(doc.documentElement.lang===lang,tag+' language');
          // Exercise the real toolbar button, not just the modal helper.
          doc.querySelector('.app-tools [data-action="help"]').click();
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' help toolbar opens dialog');
          assert(doc.querySelector('#modal-title').textContent===(lang==='en'?'Help':'Справка'),tag+' help title');
          assert(doc.querySelector('#modal-content').textContent.includes('Ctrl+Alt+R')&&doc.querySelector('#modal-content').textContent.includes('F9'),tag+' help available directly');
          if(lang==='en')assert(!/[А-Яа-яЁё]/.test(doc.querySelector('#modal-content').textContent),tag+' English help fully translated');
          assert(!doc.querySelector('.appbar .app-name'),tag+' no duplicate window title');
          win.eval('closeModal();');
          assert(doc.querySelector('.profilebar>label').textContent===(lang==='en'?'Profile':'Профиль'),tag+' profile label localized');
          assert(doc.querySelector('.leftpanel table').getAttribute('aria-label')===(lang==='en'?'Macros':'Макросы'),tag+' macro list accessibility localized');
          assert(doc.documentElement.scrollWidth<=width+2,tag+' root horizontal overflow');
          const footer=doc.querySelector('.footer').getBoundingClientRect();
          assert(footer.bottom<=height+2&&footer.left>=-1&&footer.right<=width+2,tag+' footer outside window');
          const update=doc.querySelector('#update-available');
          assert(update.hidden,tag+' no update indicator when up to date');
          win.eval("S.updateAvailable='0.1.0-preview.99';render()");
          assert(!update.hidden&&update.textContent===(lang==='en'?'Update available':'Доступно обновление'),tag+' passive update indicator localized');
          assert(update.title.includes('0.1.0-preview.99'),tag+' indicator names available version');
          assert(!doc.querySelector('#overlay').classList.contains('visible'),tag+' update discovery never opens a dialog');
          assert(update.scrollWidth<=update.clientWidth&&update.getBoundingClientRect().right<=width,tag+' update indicator fits');
          assert(doc.querySelector('.footer').getBoundingClientRect().bottom<=height+2,tag+' update indicator keeps footer in bounds');
          win.eval("window.savedUpdateCall=call;window.updateCalls=[];call=(...args)=>{window.updateCalls.push(args)}");
          update.click();
          assert(win.updateCalls.some(args=>args[0]==='checkUpdate')&&!win.updateCalls.some(args=>args[0]==='applyUpdate'),tag+' update click checks, does not install');
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' manual click opens existing update flow');
          win.eval('closeModal();call=window.savedUpdateCall;S.playing=true;render()');
          assert(update.hidden,tag+' available update never overlays playback');
          win.eval("S.playing=false;S.updateAvailable='';render()");
          assert(update.hidden,tag+' update indicator clears on current release');
          for(const panel of doc.querySelectorAll('.workspace,.leftpanel,.rightpanel,.profilebar')){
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
          win.eval("changeStepSelection([1]);changeStepSelection([2])");
          assert(doc.querySelectorAll('#step-list tr.selected').length===1&&doc.querySelector('#step-list tr[data-row="2"]').classList.contains('selected'),tag+' incremental selection removes previous row');
          win.eval("changeStepSelection(S.steps.map(s=>s.n));changeStepSelection([3])");
          assert(doc.querySelectorAll('#step-list tr.selected').length===1&&doc.querySelector('#step-list tr[data-row="3"]').classList.contains('selected'),tag+' bulk to sparse selection');
          const selectAll=doc.querySelector('[data-action="selectAll"]'),selectMacros=doc.querySelector('[data-action="selectMacros"]');
          assert(selectAll.title===(lang==='en'?'Select all':'Выделить всё'),tag+' concise step selection');
          assert(selectMacros.disabled&&selectMacros.title===(lang==='en'?'The only macro is selected.':'Выбран единственный макрос.'),tag+' redundant macro selection disabled');
          assert(selectMacros.getAttribute('aria-label')===(lang==='en'?'Select all':'Выделить всё'),tag+' concise macro selection label');
          assert(doc.querySelector('#step-detail-toggle').title===(lang==='en'?'Show individual steps':'Показать отдельные шаги'),tag+' clear key detail tooltip');
          win.eval("window.originalSteps=S.steps;window.originalKey=S.dataKey;S.steps=[{n:1,type:'key_down',vk:13,sc:28,delay:12,detail:'Key down: Enter (VK 0D, SC 01C)'},{n:2,type:'key_up',vk:13,sc:28,delay:90,detail:'Key up: Enter (VK 0D, SC 01C)'}];S.dataKey='compact-test';selection=[];render();");
          assert(doc.querySelectorAll('#step-list tr').length===1,tag+' adjacent key pair compacted');
          assert(doc.querySelector('#step-list tr').textContent.includes('Enter'),tag+' key name visible');
          doc.querySelector('#step-list tr').click();
          assert(win.eval('selection.join(",")')==='1,2',tag+' select both physical events');
          doc.querySelector('#step-list tr').dispatchEvent(new win.MouseEvent('dblclick',{bubbles:true}));
          assert(doc.querySelector('#edit-hold').value==='90',tag+' pair hold editable');
          win.eval('closeModal();');
          doc.querySelector('#step-detail-toggle').click();
          assert(doc.querySelectorAll('#step-list tr').length===2,tag+' detailed view');
          doc.querySelector('#step-detail-toggle').click();
          assert(doc.querySelectorAll('#step-list tr').length===1,tag+' compact view restored');
          // Fold a sequence visually; using the arrow never alters event timing.
          win.eval("S.steps=Array.from({length:5},(_,i)=>({n:i+1,type:'wheel',button:i<4?'WheelDown':'WheelUp',x:10,y:20,detail:i<4?'Scroll down — X=10 Y=20':'Scroll up — X=10 Y=20',delay:i*20}));S.dataKey='repeat-test';selection=[];render()");
          assert(doc.querySelectorAll('#step-list tr').length===2,tag+' wheel group folded by default');
          assert(doc.querySelector('.repeat-count').textContent==='×4',tag+' exact repeat count');
          doc.querySelector('#step-list tr[data-row="1"]').click();
          assert(win.eval('selection.join(",")')==='1,2,3,4',tag+' collapsed row selects all underlying steps');
          const arrow=doc.querySelector('[data-repeat-toggle="1"]');
          assert(arrow.getAttribute('aria-expanded')==='false',tag+' folded state accessible');
          arrow.click();
          assert(doc.querySelectorAll('.repeat-child').length===4,tag+' four individual steps revealed');
          assert(doc.querySelectorAll('#step-list tr.selected').length===4,tag+' expanded selection preserved');
          doc.querySelector('#step-list tr[data-row="2"]').click();
          assert(win.eval('selection.join(",")')==='2',tag+' individual expanded step selection');
          doc.querySelector('[data-repeat-toggle="1"]').click();
          assert(win.eval('selection.length')===0,tag+' collapse clears only hidden partial selection');
          assert(doc.querySelectorAll('#step-list tr').length===2,tag+' fold restored');
          assert(doc.querySelector('.repeat-toggle').scrollWidth<=doc.querySelector('.repeat-toggle').clientWidth,tag+' repeat control fits');
          win.eval("S.steps=window.originalSteps;S.dataKey=window.originalKey;selection=[1,3];render();");
          assert(doc.querySelector('#step-title').title.includes(state.macros[0].name),tag+' long-name tooltip');
          assert(doc.querySelector('[data-action="moveUp"]').disabled,tag+' multi-selection move disabled');
          assert(!doc.querySelector('[data-action="editStep"]').disabled,tag+' bulk delay enabled');
          const editMenu=doc.querySelector('#step-context [data-action="editStep"]');
          const editTool=doc.querySelector('.step-tools [data-action="editStep"]');
          const editLabel=lang==='en'?'Edit':'Редактировать';
          assert(editMenu.textContent===editLabel&&editTool.getAttribute('aria-label')===editLabel,tag+' stable edit label for multiple steps');
          win.eval("action('editStep')");
          assert(doc.querySelector('#delay-input')&&doc.querySelector('#modal-title').textContent===(lang==='en'?'Edit delays':'Изменить паузы'),tag+' bulk delay dialog retained');
          win.eval("closeModal();changeStepSelection([2])");
          assert(editMenu.textContent===editLabel&&editTool.getAttribute('aria-label')===editLabel,tag+' same edit label for a single step');
          win.eval("changeStepSelection([1,3]);render()");
          assert(doc.querySelector('[data-action="undoStep"]').disabled,tag+' undo disabled');
          assert(doc.querySelector('#duration').textContent.includes('≈'),tag+' nominal duration');
          win.eval("window.stepDeleteCall=call;window.stepDeleteRequests=[];call=(...args)=>{if(args[0]==='deleteStep')window.stepDeleteRequests.push(args)};selection=[1,3];action('deleteStep')");
          assert(doc.querySelector('.delete-step-ranges').textContent.includes('1, 3'),tag+' step deletion identifies visible numbers');
          assert(doc.querySelector('.modal-object strong').textContent.includes('Очень длинное название'),tag+' step deletion identifies macro');
          win.eval('selection=[2]');
          doc.querySelector('#modal-ok').click();
          assert(win.stepDeleteRequests.length===0,tag+' changed step selection rejects delete');
          win.eval('selection=[1,3]');
          doc.querySelector('#modal-ok').click();
          assert(win.stepDeleteRequests.length===1&&win.stepDeleteRequests[0].join('|')==='deleteStep|7|1,3',tag+' exact macro and step IDs sent');
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' step deletion waits for acknowledgement');
          win.eval('closeModal();call=window.stepDeleteCall;render()');
          assert(doc.querySelector('#step-counter').textContent.includes(lang==='en'?'Selected: 2':'Выделено: 2'),tag+' selection count');
          assert(win.getComputedStyle(doc.querySelector('#step-list')).fontSize==='13px',tag+' table type size');
          doc.querySelector('#profile-select').focus();
          win.eval("openModal('Test dialog','<p>'+('Long information. '.repeat(200))+'</p>',null,{noOK:true});");
          const modal=doc.querySelector('#modal').getBoundingClientRect();
          assert(modal.width<=width&&modal.height<=height,tag+' dialog outside window');
          win.eval('closeModal();');
          assert(doc.activeElement===doc.querySelector('#profile-select'),tag+' focus restoration');
          win.eval("keyModal('new',null,1);");
          assert(doc.activeElement===doc.querySelector('#key-preview'),tag+' key picker focus');
          assert(doc.querySelector('#modal-ok').textContent===(lang==='en'?'Start recording':'Начать запись'),tag+' new recording button');
          assert(doc.querySelector('#modal-content').textContent.includes('Enter')&&doc.querySelector('#modal-content').textContent.includes('Esc'),tag+' picker controls explained');
          doc.querySelector('#key-preview').dispatchEvent(new win.KeyboardEvent('keydown',{key:'П',code:'KeyG',shiftKey:true,bubbles:true,cancelable:true}));
          assert(doc.querySelector('#key-preview').textContent.toLowerCase().includes('shift')&&doc.querySelector('#key-preview').textContent.toLowerCase().includes('g'),tag+' physical Shift+G on Russian layout');
          win.eval("window.pickerCalls=[];window.savedCall=call;call=(...args)=>{window.pickerCalls.push(args);}");
          const enter=(opts={})=>doc.querySelector('#key-preview').dispatchEvent(new win.KeyboardEvent('keydown',{key:'Enter',code:'Enter',bubbles:true,cancelable:true,...opts}));
          enter({repeat:true});
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' repeated Enter must not confirm picker');
          enter();
          assert(!doc.querySelector('#overlay').classList.contains('visible'),tag+' Enter confirms picker');
          assert(win.pickerCalls.some(args=>args.join('|')==='startRecording|+g|1'),tag+' picker Enter preserves selected combination');
          win.eval("keyModal('new',null,1);");
          enter();
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' empty picker Enter must not close');
          doc.querySelector('#key-preview').dispatchEvent(new win.KeyboardEvent('keydown',{key:'Escape',code:'Escape',bubbles:true,cancelable:true}));
          assert(!doc.querySelector('#overlay').classList.contains('visible'),tag+' Escape cancels picker');
          win.eval('call=window.savedCall;');
          win.eval("S.startMinimized=true;S.profileNotifications=true;S.autoRecordProfile=true;S.autoUpdate=false;settingsModal();");
          assert(doc.querySelector('#start-minimized').checked,tag+' stored startup preference');
          assert(doc.querySelector('#profile-notifications').checked,tag+' stored profile notification preference');
          assert(doc.querySelector('#auto-record-profile').checked,tag+' stored automatic recording profile preference');
          assert(!doc.querySelector('#auto-update').checked,tag+' automatic installation is off by default');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Install updates automatically':'Устанавливать обновления автоматически'),tag+' auto update localization');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Notify when an application profile activates':'Уведомлять об активации профиля'),tag+' notification localization');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Start in tray':'Запускать в трее'),tag+' settings localization');
          doc.querySelector('#start-minimized').checked=false;
          doc.querySelector('#profile-notifications').checked=false;
          doc.querySelector('#auto-record-profile').checked=false;
          doc.querySelector('#auto-update').checked=true;
          doc.querySelector('#modal-cancel').click();
          win.eval('settingsModal()');
          assert(doc.querySelector('#start-minimized').checked&&doc.querySelector('#profile-notifications').checked&&doc.querySelector('#auto-record-profile').checked&&!doc.querySelector('#auto-update').checked,tag+' canceled settings must not change preferences');
          win.eval("window.testSettingsCall=null;window.savedCall=call;call=(...args)=>{window.testSettingsCall=args;}");
          doc.querySelector('#start-minimized').checked=false;
          doc.querySelector('#profile-notifications').checked=false;
          doc.querySelector('#auto-record-profile').checked=false;
          doc.querySelector('#auto-update').checked=true;
          doc.querySelector('#modal-ok').click();
          assert(win.testSettingsCall[0]==='setAppSettings'&&win.testSettingsCall[1]==='0'&&win.testSettingsCall[2]==='0'&&win.testSettingsCall[3]==='0'&&win.testSettingsCall[4]===lang&&win.testSettingsCall[5]==='1'&&win.testSettingsCall.slice(6).join('|')==='^!r|^!esc|^f9',tag+' settings save bridge');
          assert(doc.querySelector('#overlay').classList.contains('visible'),tag+' wait for save acknowledgement');
          win.eval('call=window.savedCall;closeModal();S.startMinimized=false;S.profileNotifications=false;S.autoRecordProfile=false;S.autoUpdate=true;settingsModal();');
          assert(!doc.querySelector('#start-minimized').checked&&!doc.querySelector('#profile-notifications').checked&&!doc.querySelector('#auto-record-profile').checked&&doc.querySelector('#auto-update').checked,tag+' saved preferences');
          // Capture a new stop combination, reject duplicate controls, reset just the shortcuts.
          const stopButton=doc.querySelector('#control-stop');
          assert(stopButton.textContent==='Ctrl+F9',tag+' default stop');
          const capture=(button,key,mods)=>{button.click();button.dispatchEvent(new win.KeyboardEvent('keydown',{key,...mods,bubbles:true,cancelable:true}));};
          capture(stopButton,'F8',{ctrlKey:true});
          assert(stopButton.textContent==='Ctrl+F8',tag+' capture custom stop');
          capture(doc.querySelector('#control-record'),'F8',{ctrlKey:true});
          win.eval("window.testSettingsCall=null;window.savedCall=call;call=(...args)=>{window.testSettingsCall=args;}");
          doc.querySelector('#modal-ok').click();
          assert(win.testSettingsCall===null,tag+' duplicate shortcut rejected');
          doc.querySelector('#control-defaults').click();
          assert(stopButton.textContent==='Ctrl+F9'&&doc.querySelector('#control-record').textContent==='Ctrl+Alt+R',tag+' reset controls');
          capture(stopButton,'F8',{ctrlKey:true});
          doc.querySelector('#modal-ok').click();
          assert(win.testSettingsCall.slice(6).join('|')==='^!r|^!esc|^f8',tag+' custom control bridge');
          win.eval('call=window.savedCall;closeModal();');
          win.eval("keyboardStepModal({n:1,type:'key_down',vk:13,sc:284,delay:125,detail:'NumpadEnter'});");
          assert(doc.querySelector('#edit-vk').value==='0D'&&doc.querySelector('#edit-sc').value==='11C',tag+' physical key codes');
          assert(doc.querySelector('#edit-key-kind').value==='key_down',tag+' key direction');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Key down':'Нажать клавишу'),tag+' key localization');
          win.eval("window.testKeyCall=null;window.savedCall=call;call=(...args)=>{window.testKeyCall=args;}");
          doc.querySelector('#edit-key-kind').value='key_up';
          doc.querySelector('#modal-ok').click();
          assert(win.testKeyCall&&win.testKeyCall.join('|')==='editKey|1|0D|11C|key_up|125',tag+' key edit bridge');
          win.eval('call=window.savedCall;closeModal();');
          win.eval("S.macros[0].useLayout=false;action('macroSettings');");
          assert(doc.querySelector('#macro-use-layout')&&!doc.querySelector('#macro-use-layout').checked,tag+' layout default off');
          assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Use recorded keyboard layouts':'Сохранять раскладку при воспроизведении'),tag+' layout localization');
          win.eval("window.testLayoutCall=null;window.savedCall=call;call=(...args)=>{window.testLayoutCall=args;}");
          doc.querySelector('#macro-use-layout').checked=true;
          doc.querySelector('#modal-ok').click();
          assert(win.testLayoutCall&&win.testLayoutCall.join('|')==='macroLayout|1',tag+' layout preference bridge');
          win.eval('call=window.savedCall;closeModal();');
        }
      }
      win.eval("S.playing=true;activityState={mode:'playing',name:'Running macro',step:12,steps:24,repeat:2,repeats:5};render();");
      assert(!doc.querySelector('#activity').hidden,'playback progress missing');
       assert(doc.querySelector('#lamp').classList.contains('playing'),'playback state indicator');
      assert(doc.querySelector('#activity-progress').value===35,'playback progress value');
      assert(doc.querySelector('#profile-select').disabled,'record must be disabled during playback');
      win.eval("S.playing=false;S.recording=true;activityState={mode:'recording',name:'Recording macro',count:9};render();");
      assert(doc.querySelector('#activity-detail').textContent==='Recorded: 9','recording count');
       assert(doc.querySelector('#lamp').classList.contains('recording'),'recording state indicator');
      assert(!doc.querySelector('[data-action="new"]')&&!doc.querySelector('[data-action="play"]'),'no manual recording or playback controls');
      win.eval("S.recording=false;selection=S.steps.map(s=>s.n);render();");
      assert(doc.querySelector('[data-action="selectAll"]').getAttribute('aria-pressed')==='true','clear selection label');
      win.eval("S.profiles=[{id:1,name:'',enabled:true},{id:2,name:'App A',enabled:true},{id:3,name:'App B',enabled:true}];S.selectedProfile=2;S.showCommon=true;S.macros=[{id:1,name:'Common macro',key:'F6',profileId:1,enabled:true,count:1,repeat:1},{id:2,name:'App macro',key:'F6',profileId:2,enabled:true,count:1,repeat:1},{id:3,name:'Other macro',key:'F6',profileId:3,enabled:true,count:1,repeat:1}];S.selected=2;S.dataKey='profiles';render();");
      assert(doc.querySelectorAll('#macro-list tr[data-id]').length===2,'profile filter');
      assert(doc.querySelector('#macro-list').textContent.includes('Common priority'),'common priority indicator');
      win.eval("S.showCommon=false;render()");
      assert(doc.querySelectorAll('#macro-list tr[data-id]').length===1,'hide common');
      assert(doc.querySelector('[data-action="selectMacros"]').disabled,'single already-selected macro has no select-all action');
      win.eval("S.profiles[1].enabled=false;S.macros[1].enabled=false;S.dataKey='profile-off';render()");
      assert(doc.querySelector('.macro-actions [data-action="toggleMacro"]').disabled,'cannot enable macro in disabled profile');
      win.eval("S.profiles[1].enabled=true;S.macros[1].enabled=true;S.dataKey='profile-on';render()");
      const originalExe=String.raw`D:\Program Files\Games\The Crust\Binaries\Win64\TheCrust-Win64-Shipping.exe`;
      win.eval('S.profiles[1].exePath='+JSON.stringify(originalExe)+';S.profiles[2].exePath="C:/Other/Other.exe";S.showCommon=true;');
      for(const lang of ['ru','en']){
        win.eval("applyInterfaceLanguage("+JSON.stringify(lang)+");manageProfilesModal()");
        const tag='profile manager '+lang,manager=doc.querySelector('#manage-profile');
        const editProfile=doc.querySelector('#profile-edit'),newProfile=doc.querySelector('#profile-new');
        const toggleProfile=doc.querySelector('#profile-toggle'),deleteProfile=doc.querySelector('#profile-delete');
        assert(manager.options.length===3&&manager.value==='2'&&!editProfile.disabled,tag+' selected profile can be edited');
        assert(editProfile.textContent===(lang==='en'?'Change name and settings':'Изменить название и настройки')&&editProfile.classList.contains('default'),tag+' explicit primary edit action');
        const actions=doc.querySelector('.profile-actions');
        assert([...actions.querySelectorAll('button')].map(b=>b.id).join(',')==='profile-edit,profile-new,profile-duplicate,profile-toggle,profile-delete',tag+' five original actions with edit first');
        const primary=editProfile.getBoundingClientRect(),secondary=newProfile.getBoundingClientRect(),grid=actions.getBoundingClientRect();
        assert(Math.abs(primary.width-grid.width)<2&&primary.bottom<secondary.top,tag+' editing gets its own full-width row');
        const app=doc.querySelector('#managed-profile-app'),summary=doc.querySelector('#managed-profile-summary');
        assert(app.textContent===(lang==='en'?'Application: ':'Приложение: ')+'TheCrust-Win64-Shipping.exe'&&app.title===originalExe,tag+' only EXE filename shown; original path available');
        assert(summary.textContent===(lang==='en'?'Macros: 1 · Enabled':'Макросов: 1 · Включён'),tag+' macro count and clear enabled state');
        manager.value='1';manager.dispatchEvent(new win.Event('change'));
        assert(editProfile.disabled&&deleteProfile.disabled&&app.textContent===(lang==='en'?'All applications':'Все приложения'),tag+' Common profile protected');
        win.eval('S.profiles[2].enabled=false');
        manager.value='3';manager.dispatchEvent(new win.Event('change'));
        assert(summary.textContent===(lang==='en'?'Macros: 1 · Disabled':'Макросов: 1 · Отключён')&&toggleProfile.textContent===(lang==='en'?'Enable':'Включить'),tag+' disabled state and action');
        win.eval('S.profiles[2].enabled=true');
        manager.value='2';manager.dispatchEvent(new win.Event('change'));
        editProfile.click();
        assert(doc.querySelector('#profile-name').value==='App A'&&doc.querySelector('#profile-path').value===originalExe,tag+' edit preserves name and exact executable path');
        win.eval("window.profileOriginalCall=call;window.profileCalls=[];call=(...args)=>window.profileCalls.push(args)");
        const guardOn=doc.querySelector('#guard-on'),guardBody=doc.querySelector('#guard-body');
        assert(!guardOn.checked&&guardBody.hidden&&!doc.querySelector('#guard-observe'),tag+' opt-in only, no test observer');
        guardOn.click();
        assert(!guardBody.hidden&&guardBody.scrollWidth<=guardBody.clientWidth+1,tag+' protection fits profile settings');
        assert(doc.querySelector('#guard-1').children.length===3,tag+' Enter and Esc to finish');
        doc.querySelector('#guard-1').children[1].click();
        assert(doc.querySelector('#guard-1').children.length===2,tag+' Esc can be removed');
        const addKey=doc.querySelector('#guard-0').lastElementChild;
        addKey.click();
        addKey.dispatchEvent(new win.KeyboardEvent('keydown',{key:'t',code:'KeyT',bubbles:true,cancelable:true}));
        assert(doc.querySelector('#guard-0').children.length===3,tag+' protection add');
        doc.querySelector('#guard-defaults').click();
        assert(doc.querySelector('#guard-0').children.length===2&&doc.querySelector('#guard-1').children.length===3,tag+' protection defaults');
        assert(doc.querySelector('#guard-0').firstElementChild.textContent==='Enter ×',tag+' readable key label');
        doc.querySelector('#profile-name').value='The Crust';
        doc.querySelector('#modal-ok').click();
        assert(win.profileCalls.some(args=>args[0]==='profileSave'&&args[1]===2&&args[2]==='The Crust'&&args[3]===originalExe&&args[6]==='1|0|enter|enter,esc'),tag+' rename preserves profile ID and executable binding');
        win.eval('call=window.profileOriginalCall;closeModal();');
      }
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
      // Confirmation must identify actual targets, not the current selection
      // at the time the Delete button is clicked.
      win.eval("window.deleteOriginalCall=call;window.deleteCalls=[];call=(...args)=>{if(args[0]==='batchMacro')window.deleteCalls.push(args)};");
      for(const lang of ['ru','en']){
        win.eval("applyInterfaceLanguage("+JSON.stringify(lang)+");chooseMacro(2);action('deleteMacro')");
        assert(doc.querySelector('#modal-title').textContent===(lang==='en'?'Delete macro?':'Удалить макрос?'),'single delete title');
        assert(doc.querySelectorAll('.delete-macro-list li').length===1,'single delete target');
        assert(doc.querySelector('.delete-macro-list li').textContent.includes('App macro')&&doc.querySelector('.delete-macro-list li').textContent.includes('App A')&&doc.querySelector('.delete-macro-list li').textContent.includes('F6'),'single target identity');
        assert(doc.querySelector('#modal-ok').textContent===(lang==='en'?'Delete':'Удалить'),'explicit delete button');
        doc.querySelector('#modal-cancel').click();
        assert(win.deleteCalls.length===0,'cancel never deletes');
        win.eval("chooseMacro(1);chooseMacro(2,true);action('deleteMacro')");
        assert(doc.querySelectorAll('.delete-macro-list li').length===2,'multiple delete targets');
        const names=Array.from(doc.querySelectorAll('.delete-macro-list strong')).map(n=>n.textContent);
        assert(names.includes('Common macro')&&names.includes('App macro')&&!names.includes('Other macro'),'exact selected macro names');
        assert(doc.querySelector('#modal-content').textContent.includes(lang==='en'?'Common macros are removed for all applications.':'Общие макросы удаляются для всех приложений.'),'common macro warning retained');
        win.eval("chooseMacro(2)");
        doc.querySelector('#modal-ok').click();
        assert(win.deleteCalls.length===1&&win.deleteCalls[0][0]==='batchMacro'&&win.deleteCalls[0][1].split(',').sort().join(',')==='1,2'&&win.deleteCalls[0][2]==='delete','confirmed IDs frozen');
        assert(doc.querySelector('#overlay').classList.contains('visible'),'delete dialog waits for successful native acknowledgement');
        win.eval('closeModal()');
        win.deleteCalls.length=0;
      }
      win.eval("confirmMacroDeletion(Array.from({length:100},(_,i)=>({id:i+100,name:'<img src=x onerror=alert(1)> '+i,key:'F8',profileId:2})))");
      const deletionList=doc.querySelector('.delete-macro-list');
      assert(deletionList.querySelectorAll('li').length===100&&!deletionList.querySelector('img'),'all names shown safely as text');
      assert(deletionList.scrollHeight>deletionList.clientHeight&&deletionList.clientHeight<=201,'long delete list scrolls');
      win.eval("closeModal();call=window.deleteOriginalCall;chooseMacro(1);chooseMacro(2,true);render()");
      const actions=selector=>Array.from(doc.querySelectorAll(selector+' [data-action]')).map(b=>b.dataset.action).join(',');
      assert(!doc.querySelector('.menubar,[data-menu],.menu-wrap'),'classic menu removed');
      assert(actions('#macro-context')==='rename,rekey,macroSettings,createComposite,transferProfile,toggleMacro,deleteMacro','composite creation belongs in macro context');
      assert(actions('#step-context')==='addClicks,insertMacro,openNested,editStep,duplicateStep,moveUp,moveDown,deleteStep,undoStep','step context commands preserved');
      assert(actions('.macro-actions')==='transferProfile,toggleMacro,deleteMacro','macro list actions scoped');
      assert(actions('.step-tools').split(',').sort().join(',')===actions('#step-context').split(',').filter(x=>x!=='openNested').sort().join(','),'step toolbar commands match context');
      assert(doc.querySelector('.macro-detail-actions [data-action="macroSettings"] svg'),'macro settings beside macro name');
      assert(doc.querySelector('.profile-settings[data-action="manageProfiles"] svg'),'profile settings beside selector');
      assert(doc.querySelector('.app-tools [data-action="settings"] svg'),'application settings in application controls');
      assert(!doc.querySelector('.app-tools [data-action="checkUpdate"],#interface-language,#show-common'),'rare controls removed from main view');
      assert(doc.querySelector('.leftpanel #profile-select'),'profile chooser scoped to macro list');
      assert(doc.querySelector('.leftpanel [data-action="selectMacros"] svg')&&doc.querySelector('.rightpanel [data-action="selectAll"] svg'),'consistent selection icons');
      win.eval('settingsModal()');
      assert(doc.querySelector('#interface-language').value==='en'&&doc.querySelector('#settings-update'),'language and updates in settings');
      win.eval('closeModal();');
      win.eval('transferModal()');
      const mode=doc.querySelector('#transfer-mode'),target=doc.querySelector('#transfer-profile');
      assert(mode.options.length===2&&target.options.length===3,'copy to same or other profile');
      assert(doc.querySelectorAll('.delete-macro-list li').length===2,'transfer identifies selected macros');
      assert(doc.querySelector('#modal-ok').textContent==='Copy','copy action label');
      mode.value='move';mode.dispatchEvent(new win.Event('change'));
      assert(target.options.length===1&&target.value==='3','move excludes source profiles');
      assert(doc.querySelector('#modal-ok').textContent==='Move','move action label');
      win.eval('closeModal();deleteProfileModal(2)');
      assert(doc.querySelectorAll('.delete-macro-list li').length===1&&doc.querySelector('.delete-macro-list strong').textContent==='App macro','profile deletion lists only its own macros');
      const deleteOption=doc.querySelector('input[name="profile-delete"][value="delete"]');
      deleteOption.checked=true;deleteOption.dispatchEvent(new win.Event('change'));
      assert(doc.querySelector('#profile-delete-hint').textContent==='All listed macros will be deleted.','destructive profile option warning');
      win.eval('closeModal();');
      for(const cmd of ['play','new','delay','wait_image','macroMore','stepMore'])assert(!doc.querySelector('[data-action="'+cmd+'"]'),'removed command: '+cmd);
      assert(doc.querySelector('.step-order [data-action="moveUp"] svg'),'visible up arrow');
      assert(doc.querySelector('.step-order [data-action="moveDown"] svg'),'visible down arrow');
      assert(doc.querySelector('.app-tools [data-action="pauseMacros"] svg'),'global pause in application controls');
      win.eval("S.paused=true;render()");
      assert(doc.querySelector('#lamp').classList.contains('paused')&&doc.querySelector('#status').textContent==='Paused','persistent pause indication');
      assert(doc.querySelector('#active-profile').textContent==='Active profile: —','profile indicator independent of pause');
      assert(doc.querySelector('.app-tools [data-action="pauseMacros"]').getAttribute('aria-pressed')==='true','pause button state');
      assert(doc.querySelector('.app-tools [data-action="pauseMacros"]').getAttribute('aria-label')==='Resume macros','resume button accessible label');
      win.eval("S.paused=false;S.editorActive=false;S.activeProfile=3;S.selectedProfile=2;render()");
      assert(doc.querySelector('#active-profile').textContent.startsWith('Active profile: '),'runtime profile indicator independent of editor');
      win.eval("S.editorActive=true;render()");
      assert(doc.querySelector('#active-profile').textContent==='Active profile: App B','manager window must not override active profile');
      win.eval("S.activeProfile=0;render()");
      assert(doc.querySelector('#active-profile').textContent==='Active profile: —','no active profile');
      // Earlier synthetic interactions may have left a warning on screen.
      // Test priority explicitly, then advance its expiry without real-time delays.
      win.eval("clearTimeout(toast.timer);toast.active=null;toast.pending=null;finishToast();S.status='Macros processed: 1';toast('Important error','error');toast('Macro disabled.','success');render()");
      assert(doc.querySelector('#toast').textContent==='Important error','success cannot obscure error');
      win.eval("clearTimeout(toast.timer);finishToast()");
      assert(doc.querySelector('#status').textContent==='Ready'&&doc.querySelector('#lamp').classList.contains('ready'),'result does not replace live state');
      assert(doc.querySelector('#toast').textContent==='Macro disabled.','result shown separately');
      const noticeRect=doc.querySelector('#toast').getBoundingClientRect();
      assert(doc.querySelector('.app-shell').getBoundingClientRect().bottom<=noticeRect.top+1,'notice must not overlap the editor');
      win.eval("openModal('Notice test','<p>Test</p>',()=>{});");
      assert(doc.querySelector('#modal').getBoundingClientRect().bottom<=noticeRect.top+1,'notice must not overlap modal controls');
      win.eval("closeModal();");
      const sortName=doc.querySelector('[data-macro-sort="name"]');
      sortName.click();
      assert(doc.querySelector('#macro-sort-name').getAttribute('aria-sort')==='ascending','name sort ascending');
      sortName.click();
      assert(doc.querySelector('#macro-sort-name').getAttribute('aria-sort')==='descending','name sort descending');
      assert(!doc.querySelector('.rightpanel [data-macro-sort]'),'step table remains unsortable');
      win.eval("applyInterfaceLanguage('ru');render()");
      assert(doc.querySelector('.profilebar>label').textContent==='Профиль'&&doc.querySelector('#active-profile').textContent==='Активный профиль: —'&&doc.querySelector('#status').textContent==='Готово','round-trip language');
      win.eval("applyInterfaceLanguage('en');S.editorActive=false;render()");
      assert(doc.querySelector('#profile-select').value==='2','runtime state must not change editor selection');
      win.eval("S.activeProfile=0;render();profileForm(2)");
      assert(doc.querySelector('#modal-content').textContent.includes('select the game itself'),'game EXE guidance');
      assert(doc.querySelector('#profile-include-common'),'common macros preference in profile edit');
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
      win.eval(`S.macros=[{id:7,name:'Root',key:'F8',profileId:1,count:1,repeat:1,calls:[8]},{id:8,name:'Reusable',key:'',profileId:1,count:1,repeat:5,calls:[],duration:60},{id:9,name:'Cycle',key:'F9',profileId:1,count:1,repeat:1,calls:[7]}];S.selected=7;S.selectedProfile=1;S.steps=[{n:1,type:'macro_call',targetId:8,callRepeat:2,delay:5,detail:'Macro: Reusable ×2'}];S.rows=[1];S.dataKey='calls';selection=[1];macroSelection=[7];pendingPrimary=0;render();nestedMacroModal('insert');`);
      const nested=doc.querySelector('#nested-target'),search=doc.querySelector('#nested-search');
      assert(nested.options.length===1&&nested.value==='8','nested picker must hide cycles and self');
      search.value='missing';search.dispatchEvent(new win.Event('input'));
      assert(!nested.value,'search must not retain an invisible target');
      search.value='reus';search.dispatchEvent(new win.Event('input'));
      assert(nested.value==='8','search must restore matching target');
      win.eval("closeModal();nestedMacroModal('edit',S.steps[0]);");
      assert(doc.querySelector('#nested-repeat').value==='2'&&doc.querySelector('#nested-delay').value==='5','call edit must keep repeat and delay');
      win.eval('closeModal();');
      doc.querySelector('#macro-list tr[data-id="7"]').dispatchEvent(new win.MouseEvent('contextmenu',{bubbles:true,cancelable:true,clientX:24,clientY:100}));
      const composite=doc.querySelector('#macro-context [data-action="createComposite"]');
      assert(!doc.querySelector('#macro-context').hidden&&composite&&!composite.disabled,'composite creation is available on right-click');
      composite.click();
      assert(doc.querySelector('#nested-name').value.length>0&&doc.querySelector('#nested-target').options.length===3,'composite creation must expose existing macros');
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
