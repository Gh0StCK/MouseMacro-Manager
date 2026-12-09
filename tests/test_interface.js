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
const context = vm.createContext({document, window: {addEventListener() {}},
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
assert.equal(run("estimateTiming([{type:'wait_image',delay:100}],1).obsolete"),true);
assert.equal(run("estimateTiming([{type:'image_click',delay:1}],1).obsolete"),true);
assert.equal(run("unavailableReason('moveUp')"),'Шаг уже первый.');
assert.equal(run("unavailableReason('deleteStep')"),'Нельзя удалить все шаги: удали макрос целиком');
assert.equal(run("unavailableReason('undoStep')"),'Нет изменений для отмены.');
run("S.canUndo=true; S.playing=true; activityState={mode:'playing',name:'Макрос',step:2,steps:4,repeat:2,repeats:3};render();");
assert.equal(element('#activity').hidden,false);
assert.equal(element('#activity-progress').max,12);
assert.equal(element('#activity-progress').value,5);
assert.match(element('#activity-detail').textContent,/2\/4/);
assert.equal(run("unavailableReason('new')"),'Сначала заверши запись или воспроизведение.');
run("S.playing=false; S.recording=true; activityState={mode:'recording',name:'Макрос',count:12}; applyInterfaceLanguage('en');render();");
assert.equal(element('#activity-detail').textContent,'Recorded: 12');
assert.equal(element('#activity-progress').hidden,true);
run("S.recording=false;render();toast('test','warning');");
assert.equal(element('#activity').hidden,true);
assert.equal(element('#toast').dataset.kind,'warning');
assert.match(element('#step-counter').textContent,/Selected: 1/);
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
run("S.showCommon=true;S.macros[1].enabled=false;S.dataKey='disabled';render()");
assert.equal(run("macroOrigin(S.macros[0],scopedKeys())"),'');
assert.equal(run("macroEnabled(S.macros[1])"),false);
run("S.paused=true;render()");
assert.equal(element('#active-profile').textContent,'Macros paused');
run("S.paused=false; S.editorActive=false; S.activeProfile=3; S.selectedProfile=2;render()");
assert.equal(element('#active-profile').textContent,'Runtime profile: App B');
assert.equal(run("currentProfile()"),2);
assert.equal(run("visibleMacros().every(m=>macroProfile(m)!==3)"),true);
run("S.activeProfile=1;render()");
assert.equal(element('#active-profile').textContent,'Runtime profile: Common');
run("S.activeProfile=0;render()");
assert.equal(element('#active-profile').textContent,'Hotkeys inactive');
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
