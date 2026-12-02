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
        addEventListener() {}, setAttribute() {}, querySelectorAll() {return [];},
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
assert.equal(element('#step-title').textContent, 'Macro steps: Макрос <user>');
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
assert.equal(element('#step-title').textContent, 'Шаги макроса: Макрос <user>');
assert.equal(staticNode.nodeValue, 'Справка');
assert.match(element('#step-list').innerHTML, /50 мс/);
assert.equal(document.documentElement.lang, 'ru');
run("S.durationMs=12500; S.canUndo=true; render();");
assert.equal(element('#step-selection').textContent,'Выделено: 1');
assert.match(element('#step-duration').textContent,/12,5/);
assert.equal(run("actionHint('deleteStep', selectedMacro(), false).disabled"),true);
assert.equal(run("actionHint('moveUp', selectedMacro(), false).disabled"),true);
assert.equal(run("actionHint('undoStep', selectedMacro(), false).disabled"),false);
run("S.recording=true; operationProgress={recorded:12}; render();");
assert.equal(element('#progress-label').textContent,'Записано действий: 12');
assert.equal(element('#progress-bar').hidden,true);
assert.equal(run("actionHint('new', selectedMacro(), true).disabled"),true);
assert.equal(run("actionHint('finish', selectedMacro(), true).disabled"),false);
run("S.recording=false; S.playing=true; operationProgress={playing:true,name:'Тест',repeat:2,repeats:5,step:3,steps:10,completed:2}; applyInterfaceLanguage('en'); render();");
assert.equal(element('#progress-bar').value,12);
assert.equal(element('#progress-bar').max,50);
assert.match(element('#progress-label').textContent,/Тест.*Repeat 2 of 5.*Step 3 of 10/);
run("S.playing=false; S.durationMs=-1; render(); toast('Saved','success');");
assert.equal(element('#operation-progress').hidden,true);
assert.match(element('#step-duration').textContent,/Depends on image search/);
assert.equal(element('#toast').dataset.level,'success');
console.log('RU/EN renderer, cache, action availability and progress passed.');
