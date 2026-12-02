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
        addEventListener() {}, querySelectorAll() {return [];},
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
console.log('RU/EN renderer and table caching passed.');
