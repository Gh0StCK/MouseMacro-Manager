'use strict';
// Exercise the real renderer and language-switch code without extra dependencies.
// This is a DOM harness, not a real WebView2 integration test.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const source = fs.readFileSync('web/app.js', 'utf8');
const nodes = new Map();
const staticNode = {nodeValue: 'Справка', isConnected: true};
function element(selector) {
    if (!nodes.has(selector)) nodes.set(selector, {
        textContent: '', innerHTML: '', value: '', dataset: {}, style: {},
        classList: {toggle() {}, add() {}, remove() {}, contains() {return false;}},
        addEventListener() {}, querySelectorAll() {return [];}, setAttribute() {},
    });
    return nodes.get(selector);
}
const document = {
    body: {}, documentElement: {lang: 'ru'},
    createTreeWalker() {let first = true; return {nextNode() {
        if (!first) return null; first = false; return staticNode;
    }};},
    getElementById(id) {return element('#'+id);},
    querySelector: element, querySelectorAll() {return [];}, addEventListener() {}
};
// Node's EventTarget needs an options object for capture-phase removal.
const {getEventListeners}=require('node:events');
const pickerEvents = new class extends EventTarget {
    removeEventListener(type,fn,opts){super.removeEventListener(type,fn,opts===true?{capture:true}:opts);}
}();
const context = vm.createContext({document, window: pickerEvents,
    NodeFilter: {SHOW_TEXT: 4}, setTimeout() {}, clearTimeout() {}, console});
vm.runInContext(source, context);
const run = code => vm.runInContext(code, context);
run(`S = {macros:[{id:7,name:'Макрос <user>',key:'F8',count:1,repeat:1}],
selected:7,steps:[{n:1,detail:'Клик',delay:25}],rows:[1],
recording:false,playing:false,status:'Ready',version:'test',dataKey:'1'};
selection=[1]; applyInterfaceLanguage('en'); render();`);
assert.equal(element('#step-title').textContent, 'Macro steps');
assert.equal(element('#step-title').title, 'Макрос <user>');
assert.equal(staticNode.nodeValue, 'Help');
assert.match(element('#step-list').innerHTML, /25 ms/);
assert.match(element('#macro-list').innerHTML, /Макрос &lt;user&gt;/);
assert.equal(document.documentElement.lang, 'en');
const firstMarkup = element('#step-list').innerHTML;
run("S.steps[0].delay=50; render();");
assert.equal(element('#step-list').innerHTML, firstMarkup, 'unchanged data key should reuse tables');
run("S.dataKey='2'; render();");
assert.match(element('#step-list').innerHTML, /50 ms/);
run("applyInterfaceLanguage('ru'); render();");
assert.equal(element('#step-title').textContent, 'Шаги макроса');
assert.equal(staticNode.nodeValue, 'Справка');
assert.match(element('#step-list').innerHTML, /50 мс/);
assert.equal(document.documentElement.lang, 'ru');
// Nominal duration excludes variable image wait and includes the click hold.
assert.equal(run("estimateTiming([{type:'click',delay:10},{type:'click',delay:20}],2).ms"),270);
assert.equal(run("estimateTiming([{type:'key_down',delay:10},{type:'key_up',delay:200}],2).ms"),470);
assert.equal(run("estimateTiming([{type:'key_down',delay:10},{type:'click',delay:20},{type:'key_up',delay:30}],1).ms"),130);
assert.equal(run("estimateTiming([{type:'wait_image',delay:100}],1).obsolete"),true);
assert.equal(run("estimateTiming([{type:'image_click',delay:1}],1).obsolete"),true);
assert.equal(run("unavailableReason('moveUp')"),'Шаг уже первый.');
assert.equal(run("unavailableReason('deleteStep')"),'Чтобы удалить все шаги, удали макрос.');
assert.equal(run("unavailableReason('undoStep')"),'Нет изменений для отмены.');
run("S.canUndo=true; S.playing=true; activityState={mode:'playing',name:'Макрос',step:2,steps:4,repeat:2,repeats:3};render();");
assert.equal(element('#activity').hidden,false);
assert.equal(element('#activity-progress').max,12);
assert.equal(element('#activity-progress').value,5);
run("activityState={mode:'playing',name:'Macro',step:4,steps:5,compactStep:3,compactSteps:3,completed:3,compactCompleted:2,repeat:1,repeats:1};render()");
assert.equal(element('#activity-progress').value,2);
assert.equal(element('#activity-progress').max,3);
assert.equal(element('#activity-detail').textContent,'Шаг: 3/3');
run("compactSteps=false;render()");
assert.equal(element('#activity-progress').value,3);
assert.equal(element('#activity-progress').max,5);
run("compactSteps=true;activityState={mode:'playing',name:'Макрос',step:2,steps:4,repeat:2,repeats:3};render()");
assert.equal(element('#status').textContent,'Воспроизведение');
assert.equal(element('#lamp').className,'state-lamp playing');
assert.match(element('#activity-detail').textContent,/2\/4/);
assert.equal(run("unavailableReason('new')"),'Сначала заверши запись или воспроизведение.');
run("S.playing=false; S.recording=true; activityState={mode:'recording',name:'Макрос',count:12}; applyInterfaceLanguage('en');render();");
assert.equal(element('#activity-detail').textContent,'Recorded: 12');
run("activityState.compactCount=6;render()");
assert.equal(element('#activity-detail').textContent,'Recorded: 6');
run("compactSteps=false;render()");
assert.equal(element('#activity-detail').textContent,'Recorded: 12');
run("compactSteps=true;render()");
assert.equal(element('#status').textContent,'Recording');
assert.equal(element('#lamp').className,'state-lamp recording');
assert.equal(element('#activity-progress').hidden,true);
run("S.recording=false;render();toast('test','warning');");
assert.equal(element('#activity').hidden,true);
assert.equal(element('#toast').dataset.kind,'warning');
run("toast('important','error');toast('less important','warning');toast('saved','success')");
assert.equal(element('#toast').textContent,'important');
run('finishToast()');
assert.equal(element('#toast').textContent,'less important');
run('finishToast()');
assert.match(element('#step-counter').textContent,/Selected: 1/);
// Compact keyboard steps preserve raw selections and only group adjacent matching events.
const priorState=run('JSON.stringify(S)'),priorSelection=run('JSON.stringify(selection)');
run(`S.steps=[{n:1,type:'key_down',vk:13,sc:28,layout:'A',delay:10,detail:'Нажать клавишу: Enter (VK 0D, SC 01C) — HKL A'},{n:2,type:'key_up',vk:13,sc:28,layout:'A',delay:80,detail:'Отпустить клавишу: Enter (VK 0D, SC 01C) — HKL A'},{n:3,type:'key_down',vk:16,sc:42,delay:5},{n:4,type:'click',delay:20,detail:'Click'},{n:5,type:'key_up',vk:16,sc:42,delay:5}];S.dataKey='compact';selection=[1,2];applyInterfaceLanguage('ru');render();`);
assert.equal(run('stepGroups().length'),4);
assert.match(element('#step-list').innerHTML,/Клавиша: Enter<\/td>/);
assert.match(element('#step-list').innerHTML,/Удержание: 80/);
assert.match(element('#step-counter').textContent,/Шагов: 4 · Выделено: 1/);
assert.equal(run("unavailableReason('moveDown')"),'');
assert.equal(run('JSON.stringify(normalizeStepSelection([2]))'),'[1,2]');
assert.equal(run('JSON.stringify(normalizeStepSelection([1,4]))'),'[1,2,4]');
assert.equal(run('stepGroups([{n:1,type:"key_down",vk:13,sc:28,layout:"A"},{n:2,type:"key_up",vk:13,sc:28,layout:"B"}]).length'),2);
run("compactSteps=false;render();");
assert.equal(run('stepGroups().length'),5);
assert.match(element('#step-list').innerHTML,/Нажать клавишу: Enter/);
run('compactSteps=true;S='+priorState+';selection='+priorSelection+';applyInterfaceLanguage("en");render();');
console.log('RU/EN renderer, timing, controls, telemetry and table caching passed.');

run("S.profiles=[{id:1,name:'',enabled:true},{id:2,name:'App A',enabled:true},{id:3,name:'App B',enabled:true}];S.selectedProfile=2;S.showCommon=true;S.macros=[{id:1,name:'Shared',key:'!^F6',profileId:1,enabled:true,count:1,repeat:1},{id:2,name:'A',key:'^!F6',profileId:2,enabled:true,count:1,repeat:1},{id:3,name:'B',key:'^!F6',profileId:3,enabled:true,count:1,repeat:1}];S.selected=2;S.dataKey='profiles';render();");
assert.equal(run("visibleMacros().length"),2);
assert.equal(run("macroOrigin(S.macros[0],scopedKeys())"),'');
assert.equal(run("macroOrigin(S.macros[1],scopedKeys())"),'Common priority');
assert.equal(run("profileConflict('!^f6',2)"),true);
assert.equal(run("profileConflict('F7',2)"),false);
assert.match(element('#macro-list').innerHTML,/Common priority/);
assert.match(element('#macro-list').innerHTML,/macro-section/);
assert.doesNotMatch(element('#macro-list').innerHTML,/checkbox/);
run("S.showCommon=false;render()");
assert.equal(run("visibleMacros().length"),1);
assert.doesNotMatch(element('#macro-list').innerHTML,/Shared/);
assert.equal(run("unavailableReason('selectMacros')"),'Выбран единственный макрос.');
run("S.profiles[1].enabled=false;S.macros[1].enabled=false;S.dataKey='disabled-profile';render()");
assert.equal(run("unavailableReason('toggleMacro')"),'Сначала включи профиль.');
run("S.macros[1].enabled=true;S.dataKey='disabled-profile-enabled-macro';render()");
assert.equal(run("macroOrigin(S.macros[1],scopedKeys())"),'Profile disabled');
assert.equal(run("unavailableReason('toggleMacro')"),'');
run("S.profiles[1].enabled=true;S.dataKey='enabled-profile';render()");
run("S.showCommon=true;S.macros[1].enabled=false;S.dataKey='disabled';render()");
assert.equal(run("macroOrigin(S.macros[0],scopedKeys())"),'');
assert.equal(run("macroEnabled(S.macros[1])"),false);
run("S.paused=true;render()");
assert.equal(element('#active-profile').textContent,'Active profile: —');
assert.equal(element('#status').textContent,'Paused');
assert.equal(element('#lamp').className,'state-lamp paused');
run("S.paused=false; S.editorActive=false; S.activeProfile=3; S.selectedProfile=2;render()");
assert.equal(element('#active-profile').textContent,'Active profile: App B');
assert.equal(run("currentProfile()"),2);
assert.equal(run("visibleMacros().every(m=>macroProfile(m)!==3)"),true);
run("S.activeProfile=1;render()");
assert.equal(element('#active-profile').textContent,'Active profile: Common');
run("S.activeProfile=0;render()");
assert.equal(element('#active-profile').textContent,'Active profile: —');
assert.equal(element('#active-profile').title,'No active profile');
run("S.paused=true;render()");
assert.equal(element('#active-profile').title,'Hotkeys disabled');
run("S.paused=false;render()");
assert.equal(element('#active-profile').title,'No active profile');
run("S.status='Macros processed: 1';toast('Macro disabled.','success');render()");
assert.equal(element('#status').textContent,'Ready');
assert.equal(element('#toast').textContent,'Macro disabled.');
assert.equal(element('#lamp').className,'state-lamp ready');
assert.match(element('#side-status').textContent,/Ctrl\+Alt\+R — record$/);
assert.doesNotMatch(element('#side-status').textContent,/[А-Яа-яЁё]/);
run("S.pendingPlayback=true;render()");
assert.equal(element('#status').textContent,'Release the key or button');
run("S.pendingPlayback=false;S.runtimeReady=false;render()");
assert.equal(element('#status').textContent,'Hotkey registration error');
run("S.runtimeReady=true;S.updating=true;render()");
assert.equal(element('#status').textContent,'Installing update');
run("S.updating=false;S.checkingUpdate=true;render()");
assert.equal(element('#status').textContent,'Checking for updates');
run("S.checkingUpdate=false;applyInterfaceLanguage('ru');render()");
assert.equal(element('#status').textContent,'Готово');
run("applyInterfaceLanguage('en');render()");
console.log('Profile filtering, key conflicts, ownership and independent runtime indicator passed.');

run("S.paused=false; S.macros[1].enabled=true; S.dataKey='group';render();chooseMacro(1);chooseMacro(2,true);");
assert.equal(run("chosenMacros().length"),2);
assert.equal(element('#single-editor').hidden,true);
assert.equal(element('#group-editor').hidden,false);
assert.match(element('#group-title').textContent,/2/);
assert.equal(run("unavailableReason('editStep')"),'Выбери один макрос.');
assert.equal(run("unavailableReason('transferProfile')"),'');
assert.equal(run("buildTransferPlan(chosenMacros(),3).entries.filter(x=>x.conflict).length"),2);
run("changeMacroSelection([])");
assert.equal(run("chosenMacros().length"),1);
assert.equal(run("unavailableReason('deleteMacro')"),'');
assert.equal(element('#group-editor').hidden,true);
run("chooseMacro(1);chooseMacro(2,false,true)");
assert.equal(run("chosenMacros().length"),2);
run("S.selectedProfile=3;S.selected=3;render()");
assert.equal(run("chosenMacros().length"),1);
console.log('Multiple macro selection, conflict planning and editor scope passed.');

run("changeMacroSelection([3]);chooseMacro(3,true)");
assert.equal(run("chosenMacros().length"),1);
run("S.macros=[];S.selected=0;S.dataKey='empty';render()");
assert.equal(run("chosenMacros().length"),0);
console.log('Last macro remains selected; empty list has no selection.');

run("S.macros=[{id:1,name:'Shared',key:'F6',profileId:1,count:1,repeat:1},{id:2,name:'App',key:'F6',profileId:2,count:1,repeat:1}];S.selectedProfile=2;S.showCommon=true;S.selected=2;S.dataKey='unified';render();chooseMacro(1);chooseMacro(2,true);");
assert.equal(run("transferTargets(chosenMacros(),false).length"),3);
assert.equal(run("transferTargets(chosenMacros(),true).length"),1);
assert.equal(run("buildTransferPlan(chosenMacros(),1).entries.filter(x=>x.conflict).length"),2);
assert.equal(run("unavailableReason('transferProfile')"),'');
assert.equal(run("JSON.stringify(nextRowSelection([1,2,3,4],[1],1,3,false,true).ids)"),'[1,2,3]');
assert.equal(run("JSON.stringify(nextRowSelection([1,2,3,4],[1,4],4,2,true,true).ids)"),'[1,4,2,3]');
assert.equal(run("JSON.stringify(nextRowSelection([1,2,3],[2],2,2,true,false).ids)"),'[]');
console.log('Unified copy/move eligibility and shared selection algorithm passed.');
// The actual receiver must retain table data on a matching small state update.
run("S={type:'state',dataKey:'full-test',selected:7,selectedProfile:1,language:'en',profiles:[{id:1,name:'',enabled:true}],macros:[{id:7,name:'Large',key:'F8',count:10000,repeat:1}],steps:Array.from({length:10000},(_,i)=>({n:i+1,type:'click',detail:'Click',delay:1})),rows:[1],playing:false,recording:false};acceptWebState(S);");
assert.equal(run('stepGroups()===stepGroups()'),true);
assert.equal(run("normalizeStepSelection([10000,1,1,-1,10001]).join(',')"),'1,10000');
assert.equal(run("normalizeStepSelection(Array.from({length:10000},(_,i)=>10000-i)).length"),10000);
run("globalThis.savedIndex=groupedStepsCache.rowIndex");
assert.equal(run("normalizeStepSelection([9000,2]).join(',')"),'2,9000');
assert.equal(run("groupedStepsCache.rowIndex===savedIndex"),true);
run("globalThis.originalLarge=S.steps;globalThis.originalLargeKey=S.dataKey;S.steps=Array.from({length:300},(_,i)=>({n:i+1,type:i%2?'key_up':'key_down',vk:65,sc:30,delay:1}));S.dataKey='pair-index';");
assert.equal(run("normalizeStepSelection([300,2,1,18]).join(',')"),'1,2,17,18,299,300');
run("S.steps=originalLarge;S.dataKey=originalLargeKey;render()");
run("globalThis.savedSteps=S.steps;globalThis.savedGroups=stepGroups();globalThis.small={...S,rows:[2],paused:true};delete small.steps;delete small.macros;delete small.profiles;");
assert.equal(run('acceptWebState(small)'),true);
assert.equal(run('S.steps===savedSteps && stepGroups()===savedGroups'),true);
assert.equal(run('selection.join(",")'),'2');
assert.equal(element('#status').textContent,'Paused');
assert.equal(run("acceptWebState({...small,dataKey:'stale'})"),false);
assert.equal(run("S.dataKey"),'full-test');
run("acceptWebState({...S,dataKey:'new-full',steps:[{n:1,type:'click',detail:'Click',delay:25}],rows:[1]})");
assert.equal(run('stepGroups().length'),1);
assert.equal(run('S.steps===savedSteps'),false);
console.log('Large table cache, small-state updates and snapshot recovery passed.');

// Macro sorting is visual only, respects profile groups, and uses displayed counts.
run(`S={macros:[{id:11,name:'Macro 10',key:'F10',count:8,compactCount:3,profileId:2},{id:12,name:'Macro 2',key:'F2',count:4,compactCount:4,profileId:2},{id:13,name:'AAA',key:'F1',count:1,profileId:1}],profiles:[{id:1,name:'',enabled:true},{id:2,name:'App',enabled:true}],selectedProfile:2,showCommon:true,selected:11,steps:[],rows:[],recording:false,playing:false,dataKey:'sort-fixture'};macroSort={column:'',direction:1};render();`);
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[11,12,13]');
run("toggleMacroSort('name')");
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[12,11,13]');
assert.equal(run('JSON.stringify(S.macros.map(m=>m.id))'),'[11,12,13]');
assert.equal(run('chosenMacros()[0].id'),11);
run("chooseMacro(13,false,true)");
assert.equal(run('JSON.stringify(chosenMacros().map(m=>m.id))'),'[11,13]');
assert.equal(element('#macro-selected-count').textContent,' · Selected: 2');
run("toggleMacroSort('name')");
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[11,12,13]');
assert.equal(run('chosenMacros().length'),2);
run("toggleMacroSort('key')");
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[12,11,13]');
run("toggleMacroSort('count')");
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[11,12,13]');
run("compactSteps=false;render()");
assert.equal(run('JSON.stringify(visibleMacros().map(m=>m.id))'),'[12,11,13]');
run("applyInterfaceLanguage('ru');render()");
assert.equal(element('#macro-selected-count').textContent,' · Выделено: 2');
console.log('Macro sorting and selected count passed.');

// Repeated logical actions are a view over the original ordered events.
run(`S={macros:[{id:7,name:'Repeat test',key:'F8',count:11,repeat:1}],selected:7,steps:[
 {n:1,type:'wheel',button:'WheelDown',x:10,y:20,delay:0,detail:'Колесо вниз — X=10 Y=20'},
 {n:2,type:'wheel',button:'WheelDown',x:10,y:20,delay:50,detail:'Колесо вниз — X=10 Y=20'},
 {n:3,type:'wheel',button:'WheelDown',x:10,y:20,delay:70,detail:'Колесо вниз — X=10 Y=20'},
 {n:4,type:'wheel',button:'WheelUp',x:10,y:20,delay:80,detail:'Колесо вверх — X=10 Y=20'},
 {n:5,type:'wheel',button:'WheelUp',x:11,y:20,delay:90,detail:'Колесо вверх — X=11 Y=20'},
 {n:6,type:'wheel',button:'WheelUp',x:11,y:20,delay:1500,detail:'Колесо вверх — X=11 Y=20'},
 {n:7,type:'click',button:'LButton',x:10,y:20,delay:40,detail:'Левая кнопка: X=10 Y=20'},
 {n:8,type:'click',button:'LButton',x:10,y:20,delay:200,detail:'Левая кнопка: X=10 Y=20'},
 {n:9,type:'key_down',vk:13,sc:28,layout:'A',delay:10,detail:'Нажать клавишу: Enter'},
 {n:10,type:'key_up',vk:13,sc:28,layout:'A',delay:80,detail:'Отпустить клавишу: Enter'},
 {n:11,type:'key_down',vk:13,sc:28,layout:'A',delay:10,detail:'Нажать клавишу: Enter'},
 {n:12,type:'key_up',vk:13,sc:28,layout:'A',delay:70,detail:'Отпустить клавишу: Enter'}
 ],rows:[],recording:false,playing:false,dataKey:'repeat-groups'};compactSteps=true;selection=[];applyInterfaceLanguage('ru');render();globalThis.originalEvents=JSON.stringify(S.steps);globalThis.originalCall=call;globalThis.repeatCalls=[];call=(...args)=>repeatCalls.push(args);`);
assert.match(element('#step-list').innerHTML,/Колесо вниз.*×3/);
assert.match(element('#step-list').innerHTML,/Левая кнопка.*×2/);
assert.match(element('#step-list').innerHTML,/Клавиша: Enter.*×2/);
assert.equal(run('visibleStepBlocks().length'),6);
assert.equal(run('stepGroups().length'),10);
run('chooseStep(1)');
assert.equal(run('selection.join(",")'),'1,2,3');
assert.equal(run("unavailableReason('moveDown')"),'');
run("action('moveDown')");
assert.equal(run('repeatCalls.at(-1).join("|")'),'moveDown|1|3');
run("action('duplicateStep')");
assert.equal(run('repeatCalls.at(-1)[0]'),'duplicateStep');
run("action('editStep')");
assert.match(element('#modal-content').innerHTML,/3 выбранными шагами/);
run('closeModal();toggleRepeat(1);chooseStep(2)');
assert.equal(run('selection.join(",")'),'2');
assert.equal(run('visibleStepBlocks().length'),8);
run('toggleRepeat(1)');
assert.equal(run('selection.length'),0,'collapse never silently selects additional events');
run('changeStepSelection([2])');
assert.equal(run('visibleStepBlocks().length'),8,'native/individual partial selection reveals the actual step');
assert.equal(run('selection.join(",")'),'2');
run('changeStepSelection([]);toggleRepeat(1);chooseStep(9)');
assert.equal(run('selection.join(",")'),'9,10,11,12');
run("action('deleteStep')");
assert.match(element('#modal-content').innerHTML,/9–10/);
run('closeModal();changeStepSelection([]);compactSteps=false;render()');
assert.equal(run('visibleStepBlocks().length'),12);
assert.equal(run('JSON.stringify(S.steps)===originalEvents'),true);
run('call=originalCall');
console.log('Repeated actions: grouping, boundaries, exact raw selection, block move, edit, collapse and detailed view passed.');

// Availability is passive UI state, not a request to install or open a dialog.
run(`S.updateAvailable='0.1.0-preview.99';S.version='0.1.0-preview.22';S.recording=false;S.playing=false;S.updating=false;S.checkingUpdate=false;applyInterfaceLanguage('ru');render();`);
assert.equal(element('#update-available').hidden,false);
assert.equal(element('#update-available').textContent,'Доступно обновление');
assert.match(element('#update-available').title,/0.1.0-preview.99/);
run("applyInterfaceLanguage('en');render()");
assert.equal(element('#update-available').textContent,'Update available');
run('S.playing=true;render()');
assert.equal(element('#update-available').hidden,true);
run('S.playing=false;S.checkingUpdate=true;render()');
assert.equal(element('#update-available').disabled,true);
run('S.checkingUpdate=false;S.updateAvailable="";render()');
assert.equal(element('#update-available').hidden,true);
console.log('Passive localized update indicator, busy guards and reset passed.');

// The setting is off on existing installations, localized and restored from native state.
run("S.autoUpdate=undefined;applyInterfaceLanguage('ru');settingsModal()");
assert.match(element('#modal-content').innerHTML,/id="auto-update" type="checkbox" > Устанавливать обновления автоматически/);
run("S.autoUpdate=true;applyInterfaceLanguage('en');settingsModal()");
assert.match(element('#modal-content').innerHTML,/id="auto-update" type="checkbox" checked> Install updates automatically/);
console.log('Opt-in automatic update toggle and localization passed.');

// Nested macro picker: only eligible targets; IDs, not hotkeys/names, identify links.
run(`S={macros:[{id:1,name:'Root',key:'F8',profileId:2,calls:[2]},{id:2,name:'Reusable',key:'',profileId:2,calls:[]},{id:3,name:'Cycle',key:'F7',profileId:2,calls:[1]},{id:4,name:'Common',key:'',profileId:1,calls:[]},{id:5,name:'Foreign',key:'F5',profileId:3,calls:[]}],profiles:[{id:1,name:'Common'},{id:2,name:'App'},{id:3,name:'Other'}],selected:1,selectedProfile:2,steps:[],rows:[]};applyInterfaceLanguage('en');`);
assert.equal(run("nestedCandidates(1,2,'').map(m=>m.id).sort().join(',')"),'2,4');
assert.equal(run("nestedCandidates(1,2,'reus').map(m=>m.id).join(',')"),'2');
assert.equal(run("nestedCandidates(0,1,'').map(m=>m.id).join(',')"),'4');
assert.equal(run("buildTransferPlan([S.macros[1],S.macros[3]],1).entries.some(m=>m.conflict)"),false);
assert.equal(run("estimateTiming([{type:'macro_call',delay:10,callDuration:120,callRepeat:3},{type:'click',delay:20}],2).ms"),930);
console.log('Nested macro candidates, optional keys and duration passed.');
// A collapsed run is one visible block and can be the insertion anchor.
assert.equal(run("pendingPrimary=0;unavailableReason('insertMacro',S.macros[0],{busy:false,count:2,n:2,rawN:2,number:1,shown:[],canCopy:true,moveTargets:[],chosen:[S.macros[0]],selectedGroups:[{},{}],selectedBlocks:[{}]})"),'');

// Service shortcuts must be configurable without changing stored macro keys.
assert.equal(run("isProtectedKey('F9')"),false,'plain F9 is no longer reserved');
assert.equal(run("isProtectedKey('^F9')"),true,'default stop shortcut is reserved');
run("S.serviceKeys={record:'^!g',cancel:'^!esc',stop:'^f8'};S.pendingPlayback=true;render()");
assert.equal(run("isProtectedKey('^!g')"),true,'record shortcut reserved');
assert.equal(run("isProtectedKey('^F8')"),true,'custom stop shortcut reserved');
assert.equal(run("isProtectedKey('^F9')"),false,'old stop shortcut released');
assert.match(element('#side-status').textContent,/Ctrl\+F8 — cancel launch$/);
run("S.pendingPlayback=false;S.playing=true;render()");
assert.match(element('#side-status').textContent,/Ctrl\+F8 — stop playback$/);
run("S.playing=false;S.macros[0].key='^F8';render()");
assert.equal(run("macroOrigin(S.macros[0],scopedKeys())"),'Control hotkey priority');
assert.match(element('#macro-list').innerHTML,/Control hotkey priority/);
run("delete S.serviceKeys;render()");
assert.equal(run("S.macros[0].key"),'^F8','reservation never changes the macro binding');
assert.equal(run("macroOrigin(S.macros[0],scopedKeys())"),'');
assert.doesNotMatch(element('#macro-list').innerHTML,/Control hotkey priority/);
console.log('Configurable control shortcut reservations and live status passed.');

// An earlier fragment in the translation dictionary must not truncate help text.
for(const phrase of [' — запись и сохранение',' — отмена записи',' — остановка макроса'])assert.doesNotMatch(run('tr('+JSON.stringify(phrase)+')'),/[А-Яа-яЁё]/);

// Simulated WebView lifecycle, no system buttons or user profiles involved.
const overlayClasses=new Set();
element('#overlay').classList={add:k=>overlayClasses.add(k),remove:k=>overlayClasses.delete(k),contains:k=>overlayClasses.has(k)};
element('#key-preview').focus=()=>{};
document.hasFocus=()=>true;
run("window.messages=[];call=(...args)=>window.messages.push(args.join('|'))");
const listenerCounts=()=>['keydown','mousedown','mouseup','auxclick','wheel'].map(t=>getEventListeners(pickerEvents,t).length);
const idleListeners=listenerCounts();
for(let cycle=0;cycle<100;cycle++)for(const paused of [false,true]){
 run("S.paused="+paused+";keyModal('new',null,1)");
 assert.equal(pickerEvents.messages.at(-1),'picker|on|initial');
 for(const [button,key] of [[1,'MButton'],[3,'XButton1'],[4,'XButton2']]){
  const down=new Event('mousedown',{cancelable:true});
  down.button=button;
  pickerEvents.dispatchEvent(down);
  assert.equal(element('#key-preview').textContent,key);
  assert.equal(down.defaultPrevented,true);
 }
 document.hasFocus=()=>false;
 pickerEvents.dispatchEvent(new Event('blur'));
 assert.equal(pickerEvents.messages.at(-1),'picker|off','Alt+Tab must disarm native capture');
 for(const button of [1,3,4]){
  const down=new Event('mousedown',{cancelable:true});down.button=button;
  pickerEvents.dispatchEvent(down);assert.equal(down.defaultPrevented,false);
 }
 document.hasFocus=()=>true;
 pickerEvents.dispatchEvent(new Event('focus'));
 assert.equal(pickerEvents.messages.at(-1),'picker|on','resume must not request native focus again');
 run("closeModal()");
 assert.equal(pickerEvents.messages.at(-1),'picker|off');
 const count=pickerEvents.messages.length;
 pickerEvents.dispatchEvent(new Event('focus'));
 assert.equal(pickerEvents.messages.length,count);
 for(const button of [1,3,4]){
  const down=new Event('mousedown',{cancelable:true});down.button=button;
  pickerEvents.dispatchEvent(down);assert.equal(down.defaultPrevented,false);
 }
 run("keyModal('new',null,1);settingsModal()");
 assert.equal(pickerEvents.messages.at(-1),'picker|off','replacement must end capture');
 assert.equal(run('keyPickerActive'),false);
 run("closeModal();keyModal('new',null,1)");
 pickerEvents.dispatchEvent(new Event('pagehide'));
 assert.equal(run('keyPickerActive'),false);
 assert.equal(pickerEvents.messages.at(-1),'picker|off');
 assert.deepEqual(listenerCounts(),idleListeners);
}
console.log('Picker mouse capture, blur/refocus, cancellation, replacement and reopening passed.');

// A protected window must not look like a globally paused manager.
run("S={language:'en',guardCount:1};applyInterfaceLanguage('en');renderRuntimeStatus()");
assert.equal(element('#status').textContent,'Typing protection active');
run("S.guardCount=0;renderRuntimeStatus()");
assert.equal(element('#status').textContent,'Ready');
assert.equal(run("guardKeyLabel('^+numpadenter')"),'Ctrl + Shift + Numpad Enter');
assert.equal(run("guardKeyLabel('esc')"),'Esc');
assert.equal(run("guardKeyLabel('+1')"),'Shift + 1');
assert.equal(run("guardKeyLabel('t')"),'T');
