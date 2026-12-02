'use strict';
// Localization: only authored UI strings are translated. Interpolated user
// values are passed through untouched, including macro names and image paths.
// BEGIN UI TRANSLATIONS
let interfaceLanguage = 'ru';
const EN = {
  "MouseMacro — менеджер действий": "MouseMacro — macro manager",
  "Файл": "File",
  "Макрос": "Macro",
  "Сервис": "Tools",
  "Справка": "Help",
  "Новая запись": "New recording",
  "Выход": "Exit",
  "Воспроизвести": "Play",
  "Переименовать": "Rename",
  "Сменить клавишу": "Change hotkey",
  "Копировать": "Copy",
  "Удалить": "Delete",
  "Добавить клики": "Add clicks",
  "Ждать изображение": "Wait for image",
  "Изменить паузы": "Edit delays",
  "Как пользоваться": "How to use",
  "Проверить обновления": "Check for updates",
  "О программе": "About",
  "Записать": "Record",
  "Отмена": "Cancel",
  "Повторы:": "Repeats:",
  "Макросы (": "Macros (",
  "Название": "Name",
  "Клавиша": "Hotkey",
  "Шагов": "Steps",
  "Макросов пока нет — нажми «Записать»": "No macros yet — click Record",
  "Макросов пока нет": "No macros yet",
  "Добавить": "Add",
  "Шаги макроса:": "Macro steps:",
  "Выделить все": "Select all",
  "Действие": "Action",
  "Пауза перед": "Delay before",
  "Выберите макрос слева": "Select a macro on the left",
  "Дублировать выбранные шаги (Ctrl+D)": "Duplicate selected steps (Ctrl+D)",
  "Дублировать": "Duplicate",
  "Поднять шаг": "Move step up",
  "Опустить шаг": "Move step down",
  "Вверх": "Up",
  "Вниз": "Down",
  "Редактировать шаг": "Edit step",
  "Удалить шаг": "Delete step",
  "Отменить последнее изменение шагов (Ctrl+Z)": "Undo last step edit (Ctrl+Z)",
  "Отменить": "Undo",
  "Готово — F9 для аварийной остановки": "Ready — F9 for emergency stop",
  "Готово": "Ready",
  "Ctrl+Alt+R — запись • F9 — стоп": "Ctrl+Alt+R — record • F9 — stop",
  "F9 — остановить воспроизведение": "F9 — stop playback",
  "Ctrl+Alt+R — сохранить • Ctrl+Alt+Esc — отменить": "Ctrl+Alt+R — save • Ctrl+Alt+Esc — cancel",
  "Закрыть": "Close",
  "Сохранить запись": "Save recording",
  "Сохранить": "Save",
  "Демонстрационный режим HTML: открой через AHK.": "HTML demo mode: open via AutoHotkey.",
  "Ошибка связи с AHK: ": "AHK connection error: ",
  "Шагов пока нет": "No steps yet",
  "Выбери макрос слева": "Select a macro on the left",
  "Шагов: ": "Steps: ",
  " · Повторов: ": " · Repeats: ",
  "мс": "ms",
  "Горячая клавиша нового макроса": "Hotkey for new macro",
  "Клавиша для копии": "Hotkey for the copy",
  "Сменить горячую клавишу": "Change hotkey",
  "Нажми клавишу, сочетание или боковую кнопку мыши:": "Press a key, key combination or mouse side button:",
  "Нажми клавиши или боковую кнопку": "Press keys or a mouse side button",
  "Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; F9 и Ctrl+Alt+R/Esc зарезервированы. Одиночная буква перехватывается во всех приложениях.": "Supported: F1–F24, letters, digits, numpad, navigation keys, XButton1/XButton2 and middle mouse button, including Ctrl/Alt/Shift combinations. Win and system shortcuts are prohibited; F9 and Ctrl+Alt+R/Esc are reserved. Single-letter hotkeys intercept input in all applications.",
  "Сначала нажми допустимую клавишу или кнопку.": "Press a valid key or button first.",
  "Эта клавиша зарезервирована. Выбери другую.": "This hotkey is reserved. Choose another.",
  "Подтвердить": "Confirm",
  "Системная или служебная клавиша: выбери другую.": "System or reserved key: choose another.",
  "Сначала выдели один или несколько шагов.": "Select one or more steps first.",
  "Сначала выдели один или несколько шагов": "Select one or more steps first",
  "Изменить паузу": "Edit delay",
  "Массовое изменение пауз": "Edit multiple delays",
  "Пауза ПЕРЕД ": "Delay BEFORE ",
  "шагом №": "step #",
  " выбранными шагами": " selected steps",
  "1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.": "1000 ms = 1 second. Changes apply to all selected steps.",
  "Введи задержку от 0 до 600000 мс": "Enter a delay from 0 to 600000 ms",
  "Нужна задержка от 0 до 600000 мс": "Delay must be between 0 and 600000 ms",
  "Применить": "Apply",
  "Выбери клик или прокрутку мыши.": "Select a click or scroll action.",
  "Левая кнопка": "Left button",
  "Правая кнопка": "Right button",
  "Средняя кнопка": "Middle button",
  "Колесо вверх": "Scroll up",
  "Колесо вниз": "Scroll down",
  "Редактирование шага №": "Edit step #",
  "Координата X:": "X coordinate:",
  "Координата Y:": "Y coordinate:",
  "Действие мыши:": "Mouse action:",
  "Пауза ПЕРЕД шагом, мс:": "Delay BEFORE step, ms:",
  "Здесь меняются направление прокрутки или кнопка, координаты и пауза одного шага. Для нескольких пауз используй «Изменить паузы».": "Edit the scroll direction or button, coordinates and delay of one step. Use Edit delays to change multiple delays.",
  "Координаты должны быть целыми числами, пауза — неотрицательной.": "Coordinates must be integers and delay must be non-negative.",
  "Координаты: -100000…100000; пауза: 0…600000 мс.": "Coordinates: -100000…100000; delay: 0…600000 ms.",
  "Клик по изображению удалён. Удали старый шаг и запиши обычный клик.": "Image clicking was removed. Delete the old step and record a normal click.",
  "Ожидание изображения": "Wait for image",
  "Настроить: ": "Configure: ",
  "Файл изображения:": "Image file:",
  "PNG, BMP или JPG": "PNG, BMP or JPG",
  "Обзор...": "Browse...",
  "Предпросмотр образца": "Template preview",
  "Проверить изображение": "Test image",
  "Окно временно скроется. Клик не выполняется.": "The window will hide temporarily. No click will be performed.",
  "Максимальное ожидание:": "Maximum wait:",
  "0 — однократная проверка, максимум 60 000 мс": "0 — single check, maximum 60,000 ms",
  "Допуск цвета (0–255):": "Color tolerance (0–255):",
  "Левая": "Left",
  "Правая": "Right",
  "Средняя": "Middle",
  "Пауза перед шагом:": "Delay before step:",
  "Если изображение не появится за отведённое время, макрос остановится.": "If the image does not appear within the time limit, the macro stops.",
  "Все числовые поля должны быть заполнены целыми числами": "All numeric fields must contain integers",
  "Выбери файл изображения": "Select an image file",
  "Проверь числовые значения": "Check the numeric values",
  "Сначала заверши текущую запись или воспроизведение.": "Finish recording or playback first.",
  "Версия: ": "Version: ",
  "Локальная программа на AutoHotkey v2 + WebView2.": "Local application built with AutoHotkey v2 and WebView2.",
  "Обновления загружаются из репозитория Gh0StCK/MouseMacro-Manager на GitHub. Макросы и изображения не заменяются.": "Updates are downloaded from Gh0StCK/MouseMacro-Manager on GitHub. Macros and images are preserved.",
  "Сначала заверши запись или воспроизведение.": "Finish recording or playback first.",
  "Проверка обновлений": "Checking for updates",
  "Проверяю доступные версии на GitHub…": "Checking available versions on GitHub…",
  "Завершить программу? Во время записи лучше сначала сохранить её сочетанием Ctrl+Alt+R.": "Exit the application? Save an active recording with Ctrl+Alt+R first.",
  "Сначала закончи запись или воспроизведение.": "Finish recording or playback first.",
  "Переименовать макрос": "Rename macro",
  "Название:": "Name:",
  "Название не может быть пустым": "Name cannot be empty",
  "Удалить макрос?": "Delete macro?",
  "Будет удалён «": "Delete “",
  "» вместе со всеми ": "” and all its ",
  " шагами.": " steps.",
  "Для вставки выбери один шаг или сними выделение.": "Select one step for insertion or clear the selection.",
  "Выбери один шаг.": "Select one step.",
  "Шаг не найден.": "Step not found.",
  "Клик по изображению удалён. Удали этот устаревший шаг или запиши обычный клик.": "Image clicking was removed. Delete this obsolete step or record a normal click.",
  "Для перемещения выбери один шаг": "Select one step to move",
  "Сначала выдели шаги для удаления": "Select steps to delete first",
  "Нельзя удалить все шаги: удали макрос целиком": "Cannot delete every step; delete the entire macro instead",
  "Удалить выбранные шаги?": "Delete selected steps?",
  "Будут удалены ": "Delete ",
  " шагов. Паузы удалённых шагов перейдут к следующим оставшимся шагам.": " steps. Their delays will be carried over to the next remaining steps.",
  "Повторы: от 1 до 1000": "Repeats: 1 to 1000",
  "Доступно обновление": "Update available",
  "Текущая версия: ": "Installed version: ",
  "Новая версия: ": "New version: ",
  "После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова. Пользовательские макросы и изображения сохранятся.": "After confirmation, the app closes, the updater replaces the program files, and the app restarts. Your macros and images are preserved.",
  "Установить обновление": "Install update",
  "Обновлений нет": "No updates available",
  "Установлена актуальная версия ": "You have the latest version ",
  "Не удалось проверить обновления": "Could not check for updates",
  "Проверь подключение к интернету и попробуй ещё раз.": "Check your Internet connection and try again.",
  "Сначала заверши текущую операцию и закрой открытое окно.": "Finish the current operation and close the open dialog first.",
  "Образец": "Template",
  "Изображение выбрано": "Image selected",
  "Язык интерфейса": "Interface language",
  "Выделено: ": "Selected: ",
  "Расчётное время: ": "Estimated time: ",
  "Не учитывает время ожидания изображения и системные задержки.": "Excludes image-wait time and system delays.",
  " + ожидание изображения": " + image wait",
  "Неизвестно — устаревшие шаги": "Unavailable — obsolete steps",
  "Запись: ": "Recording: ",
  "Записано: ": "Recorded: ",
  "Выполнение: ": "Playing: ",
  "Шаг: ": "Step: ",
  " · Повтор: ": " · Repeat: ",
  "Выбери макрос.": "Select a macro.",
  "Нет активной записи.": "No recording in progress.",
  "Нет активного воспроизведения.": "No playback in progress.",
  "Нет шагов для выделения.": "No steps to select.",
  "Нет изменений для отмены.": "No edits to undo.",
  "Выбери один или несколько шагов.": "Select one or more steps.",
  "Выбери ровно один шаг.": "Select exactly one step.",
  "Шаг уже первый.": "Step is already first.",
  "Шаг уже последний.": "Step is already last.",
  "Достигнут предел 10 000 шагов.": "The 10,000-step limit has been reached.",
  "Копии превысят предел 10 000 шагов.": "Copies would exceed the 10,000-step limit.",
  "Устаревший шаг: удали его.": "Obsolete step: delete it.",
  "Начать запись (Ctrl+Alt+R)": "Start recording (Ctrl+Alt+R)",
  "Сохранить запись (Ctrl+Alt+R)": "Save recording (Ctrl+Alt+R)",
  "Отменить запись (Ctrl+Alt+Esc)": "Cancel recording (Ctrl+Alt+Esc)",
  "Запустить выбранный макрос": "Run selected macro",
  "Остановить воспроизведение (F9)": "Stop playback (F9)",
  "Изменить название макроса": "Change macro name",
  "Назначить горячую клавишу": "Assign hotkey",
  "Создать копию макроса с новой клавишей": "Copy macro with a new hotkey",
  "Удалить макрос целиком": "Delete entire macro",
  "Добавить записанные клики после выделенного шага или в конец": "Record clicks after selected step or at end",
  "Добавить ожидание изображения после выделенного шага или в конец": "Add image wait after selected step or at end",
  "Изменить паузу перед выделенными шагами": "Edit delay before selected steps",
  "Выделить все шаги макроса": "Select all macro steps",
  "Редактировать один выбранный шаг": "Edit one selected step",
  "Удалить выделенные шаги": "Delete selected steps",
  "Переместить выбранный шаг вверх": "Move selected step up",
  "Переместить выбранный шаг вниз": "Move selected step down",
  "Число повторов при запуске (1–1000)": "Number of repeats when run (1–1000)",
  "Справка по управлению": "Controls and shortcuts",
  "Проверить наличие новой версии": "Check for a new version",
  "Версия и сведения о программе": "Version and application information",
  "Закрыть программу": "Exit application",
  "Ошибка: ": "Error: ",
  "Снять выделение": "Clear selection",
  "Выделить все шаги макроса; Esc — снять выделение": "Select all macro steps; Esc clears selection",
  "Снять выделение со всех шагов (Esc)": "Clear all selected steps (Esc)",
  "Ход воспроизведения": "Playback progress",
  "Достигнут предел 1 000 макросов.": "The 1,000-macro limit has been reached."
};
const patternSpecials = String.fromCharCode(92)+'^$.*+?()[]{}|';
const englishPattern = new RegExp(Object.keys(EN).sort((a,b)=>b.length-a.length).map(key=>Array.from(key,c=>patternSpecials.includes(c)?String.fromCharCode(92)+c:c).join('')).join('|'),'g');
function tr(text){return interfaceLanguage==='en'?String(text).replace(englishPattern,key=>EN[key]):String(text);}
function loc(parts,...values){return parts.reduce((out,part,i)=>out+tr(part)+(i<values.length?String(values[i]):''),'');}
// END UI TRANSLATIONS

const $ = (s) => document.querySelector(s);
const languageSelect = document.getElementById('interface-language');
// Snapshot authored nodes once, before render() creates rows from user data.
const staticText = [];
const textWalker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
for(let node=textWalker.nextNode();node;node=textWalker.nextNode()){
 if(/[А-Яа-яЁё]/.test(node.nodeValue))staticText.push([node,node.nodeValue]);
}
const staticAttributes = [...document.querySelectorAll('[title],[placeholder],[aria-label]')].flatMap(element =>
 ['title','placeholder','aria-label'].filter(name=>element.hasAttribute(name)).map(name=>[element,name,element.getAttribute(name)]));
function applyInterfaceLanguage(language){
 const next=language==='en'?'en':'ru';
 if(next!==interfaceLanguage){
  interfaceLanguage=next;
  for(const [node,original] of staticText){if(node.isConnected)node.nodeValue=tr(original);}
  for(const [element,name,original] of staticAttributes){if(element.isConnected)element.setAttribute(name,tr(original));}
  document.documentElement.lang=next;
  document.title=tr('MouseMacro — менеджер действий');
  closeMenus();
 }
 languageSelect.value=next;
}

let S = {macros:[],selected:0,steps:[],rows:[],recording:false,playing:false,status:'',version:'—'};
let selection = [], anchor = 0, modalAction = null, previewPath = '', previewData = '', keyCaptureListener = null, keyMouseCaptureListener = null, keyMouseReleaseListener = null, keyWheelCaptureListener = null, keyPickerActive=false;
let lastTableDataKey = null;
let timing = {ms:0,wait:false,obsolete:false};
let activityState = null;
let modalReturnFocus = null;
let lastMacroMarkup = null;
let lastStepMarkup = null; // Preserve row DOM between clicks so dblclick can fire.
const host = !!(window.chrome && window.chrome.webview && window.chrome.webview.hostObjects);
function call(cmd,...args){if(!host){toast(tr('Демонстрационный режим HTML: открой через AHK.'),'info');return;}try{window.chrome.webview.hostObjects.sync.Action(cmd,...args.map(x=>String(x??'')));}catch(e){toast(tr('Ошибка связи с AHK: ')+e.message,'error');}}
function toast(txt,kind='warning'){
 const t=$('#toast');
 t.textContent=txt;
 t.dataset.kind=['info','success','warning','error'].includes(kind)?kind:'info';
 t.style.display='block';
 clearTimeout(toast.timer);
 toast.timer=setTimeout(()=>t.style.display='none',kind==='error'||kind==='warning'?7000:4000);
}
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
function selectedMacro(){return S.macros.find(m=>m.id===S.selected)}
function displayKey(k){const raw=String(k||'');const names={'^':'Ctrl','!':'Alt','+':'Shift','#':'Win'};let i=0,parts=[];while(i<raw.length&&names[raw[i]])parts.push(names[raw[i++]]);return [...parts,raw.slice(i)].filter(Boolean).join(' + ')}
// Nominal schedule includes the click hold, but not variable image waits or OS delays.
function estimateTiming(steps,repeats){
 let target=0,elapsed=0,wait=false,obsolete=false;
 for(const step of steps){
  target+=Number(step.delay)||0;
  elapsed=Math.max(elapsed,target);
  if(step.type==='image_click')obsolete=true;
  else if(step.type==='wait_image'){wait=true;target=elapsed;}
  else if(step.type!=='wheel')elapsed+=50;
 }
 return {ms:steps.length?elapsed*repeats+50:0,wait,obsolete};
}
function formatDuration(ms){
 const locale=interfaceLanguage==='en'?'en-US':'ru-RU',en=interfaceLanguage==='en';
 const sec=Math.round(ms/100)/10;
 if(sec<60)return sec.toLocaleString(locale,{maximumFractionDigits:1})+(en?' s':' с');
 const rounded=Math.round(sec),h=Math.floor(rounded/3600),m=Math.floor(rounded%3600/60),s=rounded%60;
 return [h?h+(en?' h':' ч'):'',m?m+(en?' min':' мин'):'',s?s+(en?' s':' с'):''].filter(Boolean).join(' ');
}
const actionHints={
 new:'Начать запись (Ctrl+Alt+R)',finish:'Сохранить запись (Ctrl+Alt+R)',
 cancelRecord:'Отменить запись (Ctrl+Alt+Esc)',play:'Запустить выбранный макрос',stop:'Остановить воспроизведение (F9)',
 rename:'Изменить название макроса',rekey:'Назначить горячую клавишу',copy:'Создать копию макроса с новой клавишей',
 deleteMacro:'Удалить макрос целиком',addClicks:'Добавить записанные клики после выделенного шага или в конец',
 wait_image:'Добавить ожидание изображения после выделенного шага или в конец',
 duplicateStep:'Дублировать выбранные шаги (Ctrl+D)',delay:'Изменить паузу перед выделенными шагами',
 selectAll:'Выделить все шаги макроса; Esc — снять выделение',editStep:'Редактировать один выбранный шаг',deleteStep:'Удалить выделенные шаги',
 undoStep:'Отменить последнее изменение шагов (Ctrl+Z)',moveUp:'Переместить выбранный шаг вверх',
 moveDown:'Переместить выбранный шаг вниз',help:'Справка по управлению',about:'Версия и сведения о программе',
 checkUpdate:'Проверить наличие новой версии',exit:'Закрыть программу'
};
function unavailableReason(action,macro=selectedMacro()){
 const busy=S.recording||S.playing,count=S.steps.length,n=selection.length;
 if(action==='finish'||action==='cancelRecord')return S.recording?'':'Нет активной записи.';
 if(action==='stop')return S.playing?'':'Нет активного воспроизведения.';
 if(['help','about','exit'].includes(action))return '';
 if(busy)return 'Сначала заверши запись или воспроизведение.';
 if(action==='new'||action==='copy'){if(S.macros.length>=1000)return 'Достигнут предел 1 000 макросов.';if(action==='new')return '';}
 if(action==='checkUpdate')return '';
 if(action==='undoStep')return S.canUndo?'':'Нет изменений для отмены.';
 if(!macro)return 'Выбери макрос.';
 if(action==='selectAll'&&!count)return 'Нет шагов для выделения.';
 if(['addClicks','wait_image'].includes(action)){
  if(n>1)return 'Для вставки выбери один шаг или сними выделение.';
  if(count>=10000)return 'Достигнут предел 10 000 шагов.';
 }
 if(['duplicateStep','delay','deleteStep'].includes(action)&&!n)return 'Выбери один или несколько шагов.';
 if(action==='duplicateStep'&&count+n>10000)return 'Копии превысят предел 10 000 шагов.';
 if(action==='deleteStep'&&n>=count)return 'Нельзя удалить все шаги: удали макрос целиком';
 if(['editStep','moveUp','moveDown'].includes(action)&&n!==1)return 'Выбери ровно один шаг.';
 if(action==='moveUp'&&selection[0]===1)return 'Шаг уже первый.';
 if(action==='moveDown'&&selection[0]===count)return 'Шаг уже последний.';
 if(action==='editStep'&&S.steps.find(s=>s.n===selection[0])?.type==='image_click')return 'Устаревший шаг: удали его.';
 return '';
}
function refreshActivity(){
 const d=activityState;
 const active=d&&((d.mode==='playing'&&S.playing)||(d.mode==='recording'&&S.recording));
 $('#activity').hidden=!active;
 if(!active)return;
 const recording=d.mode==='recording';
 $('#activity-label').textContent=tr(recording?'Запись: ':'Выполнение: ')+d.name;
 $('#activity-detail').textContent=recording?tr('Записано: ')+d.count:
  tr('Шаг: ')+d.step+'/'+d.steps+tr(' · Повтор: ')+d.repeat+'/'+d.repeats;
 const bar=$('#activity-progress');
 bar.hidden=recording;
 if(!recording){
  bar.max=Math.max(1,d.steps*d.repeats);
  bar.value=Math.max(0,(d.repeat-1)*d.steps+d.step-1);
  bar.title=$('#activity-detail').textContent;
  bar.setAttribute('aria-label',tr('Ход воспроизведения'));
 }
}
function render(){
 $('#macro-count').textContent=S.macros.length;
 const tableKey=S.dataKey==null?null:S.dataKey+'|'+interfaceLanguage;
 if(tableKey===null||tableKey!==lastTableDataKey){
  const macroMarkup=S.macros.length?S.macros.map(m=>loc`<tr data-id="${m.id}" tabindex="0"><td title="${esc(m.name)}">${esc(m.name)}</td><td title="${esc(displayKey(m.key))}">${esc(displayKey(m.key))}</td><td>${m.count}</td></tr>`).join(''):tr('<tr class="placeholder"><td colspan="3">Макросов пока нет — нажми «Записать»</td></tr>');
  if(macroMarkup!==lastMacroMarkup){$('#macro-list').innerHTML=macroMarkup;lastMacroMarkup=macroMarkup;}
  // Refresh row markup only when step contents change, not when selection changes.
  // Replacing <tr> after the first click prevents a normal browser dblclick.
  const stepMarkup=S.steps.length?S.steps.map(s=>loc`<tr data-row="${s.n}" tabindex="0"><td>${s.n}</td><td title="${esc(s.detail)}">${esc(s.detail)}</td><td>${s.delay} мс</td></tr>`).join(''):'<tr class="placeholder"><td colspan="3">'+(selectedMacro()?tr('Шагов пока нет'):tr('Выбери макрос слева'))+'</td></tr>';
  if(stepMarkup!==lastStepMarkup){$('#step-list').innerHTML=stepMarkup;lastStepMarkup=stepMarkup;}
  timing=estimateTiming(S.steps,selectedMacro()?.repeat||1);
  lastTableDataKey=tableKey;
 }
 $('#macro-list').querySelectorAll('tr[data-id]').forEach(row=>row.classList.toggle('selected',Number(row.dataset.id)===S.selected));
 const selectedRows=new Set(selection);
 $('#step-list').querySelectorAll('tr[data-row]').forEach(row=>row.classList.toggle('selected',selectedRows.has(Number(row.dataset.row))));
 const macro=selectedMacro(),busy=S.recording||S.playing;
 languageSelect.disabled=!!busy;
 $('#step-title').textContent=tr('Шаги макроса:')+' '+(macro?macro.name:'—');
 $('#step-title').title=$('#step-title').textContent;
 $('#step-counter').textContent=macro?tr('Шагов: ')+S.steps.length+' · '+tr('Выделено: ')+selection.length:'';
 $('#duration').textContent=macro?tr('Расчётное время: ')+(timing.obsolete?tr('Неизвестно — устаревшие шаги'):'≈ '+formatDuration(timing.ms)+(timing.wait?tr(' + ожидание изображения'):'')):'';
 $('#duration').title=tr('Не учитывает время ожидания изображения и системные задержки.');
 if(document.activeElement!==$('#repeat')) $('#repeat').value=macro?macro.repeat:1;
 $('#repeat').disabled=!macro||busy;
 $('#repeat').title=tr(!macro?'Выбери макрос.':busy?'Сначала заверши запись или воспроизведение.':'Число повторов при запуске (1–1000)');
 $('#lamp').className='state-lamp'+(S.recording?' recording':S.playing?' playing':'');
 $('#status').textContent=S.status||tr('Готово — F9 для аварийной остановки');
 $('#status').title=$('#status').textContent;
 $('#record').innerHTML=S.recording?tr('<span class="dot">●</span> Сохранить запись'):tr('<span class="dot">●</span> Записать');
 $('#record').dataset.action=S.recording?'finish':'new';
 $('#record-cancel').hidden=!S.recording;
 document.querySelectorAll('[data-action]').forEach(b=>{
  const cmd=b.dataset.action,reason=unavailableReason(cmd,macro);
  b.disabled=!!reason;
  const allSelected=cmd==='selectAll'&&S.steps.length>0&&selection.length===S.steps.length;
  if(cmd==='selectAll')b.textContent=tr(allSelected?'Снять выделение':'Выделить все');
  b.title=tr(reason||(allSelected?'Снять выделение со всех шагов (Esc)':actionHints[cmd])||'');
 });
 $('#side-status').textContent='v'+(S.version||'—')+' • '+(S.playing?tr('F9 — остановить воспроизведение'):S.recording?tr('Ctrl+Alt+R — сохранить • Ctrl+Alt+Esc — отменить'):tr('Ctrl+Alt+R — запись • F9 — стоп'));
 refreshActivity();
}
function closeMenus(){document.querySelectorAll('.menu-wrap.open').forEach(x=>x.classList.remove('open'))}
function openModal(title,html,onOK,opt={}){if(!$('#overlay').classList.contains('visible'))modalReturnFocus=document.activeElement;modalAction=onOK;previewPath='';previewData='';$('#modal-title').textContent=title;$('#modal-content').innerHTML=html;$('#modal').classList.toggle('wide',!!opt.wide);$('#modal-ok').textContent=opt.okText||tr('Сохранить');$('#modal-ok').style.display=opt.noOK?'none':'';$('#modal-cancel').textContent=opt.cancelText||tr('Отмена');$('#overlay').classList.add('visible');setTimeout(()=>{if($('#overlay').classList.contains('visible'))($('#modal-content').querySelector('input:not([type=hidden])')||$('#modal')).focus()},50)}
function closeModal(){const wasOpen=$('#overlay').classList.contains('visible');if(keyCaptureListener){window.removeEventListener('keydown',keyCaptureListener,true);keyCaptureListener=null;}if(keyMouseCaptureListener){window.removeEventListener('mousedown',keyMouseCaptureListener,true);keyMouseCaptureListener=null;}if(keyMouseReleaseListener){window.removeEventListener('mouseup',keyMouseReleaseListener,true);window.removeEventListener('auxclick',keyMouseReleaseListener,true);keyMouseReleaseListener=null;}if(keyWheelCaptureListener){window.removeEventListener('wheel',keyWheelCaptureListener,true);keyWheelCaptureListener=null;}if(keyPickerActive){keyPickerActive=false;call('picker','off');}window.__applyCapturedMouseKey=null;modalAction=null;$('#overlay').classList.remove('visible');if(wasOpen&&modalReturnFocus?.isConnected&&!modalReturnFocus.disabled)modalReturnFocus.focus();modalReturnFocus=null}
$('#close-modal').onclick=closeModal;$('#modal-cancel').onclick=closeModal;$('#modal-ok').onclick=()=>{if(modalAction)modalAction()};
$('#overlay').addEventListener('click',e=>{if(e.target===$('#overlay'))closeModal()});
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'&&!e.ctrlKey&&!e.altKey&&!e.metaKey){
  const wasOpen=$('#overlay').classList.contains('visible')||!!$('.menu-wrap.open');
  closeMenus();closeModal();
  if(!wasOpen&&selection.length&&!e.target.closest('input,textarea,select,[contenteditable]')){
   selection=[];anchor=0;call('selectSteps','');render();
  }
 }else if(!$('#overlay').classList.contains('visible')&&!e.ctrlKey&&!e.altKey&&!e.metaKey&&(e.key==='Enter'||e.key===' ')){
  const row=e.target.closest('tr[data-row],tr[data-id]');if(row){e.preventDefault();row.click()}
 }
});
// Keyboard shortcuts affect steps only outside modal/input fields.
document.addEventListener('keydown',e=>{
 if(!e.ctrlKey||e.shiftKey||e.altKey||e.metaKey||!['d','z'].includes(e.key.toLowerCase()))return;
 if($('#overlay').classList.contains('visible'))return;
 if(e.target.closest('input,textarea,select,[contenteditable]'))return;
 e.preventDefault();
 action(e.key.toLowerCase()==='d'?'duplicateStep':'undoStep');
});
// Enter confirms an editor dialog from its text/number fields.
// Do not intercept the hotkey picker, buttons, or keyboard shortcuts.
$('#overlay').addEventListener('keydown',e=>{
 if(e.key==='Tab'){
  const items=[...$('#modal').querySelectorAll('button:not(:disabled),input:not(:disabled),select:not(:disabled),textarea:not(:disabled),[tabindex="0"]')].filter(el=>el.getClientRects().length);
  if(!items.length){e.preventDefault();return;}
  const first=items[0],last=items[items.length-1],active=document.activeElement;
  if(e.shiftKey&&(active===first||!items.includes(active))){e.preventDefault();last.focus();}
  else if(!e.shiftKey&&(active===last||!items.includes(active))){e.preventDefault();first.focus();}
  return;
 }
 if(e.key!=='Enter'||e.isComposing||e.repeat||keyPickerActive||e.ctrlKey||e.altKey||e.metaKey)return;
 const field=e.target;
 if(!(field instanceof HTMLInputElement)||!['text','number'].includes(field.type))return;
 if($('#modal-ok').style.display==='none')return;
 e.preventDefault();
 $('#modal-ok').click();
});
const fld=(label,id,value='',hint='')=>loc`<div class="form-row"><label for="${id}">${label}</label><input id="${id}" type="text" value="${esc(value)}">${hint?loc`<div class="hint">${esc(hint)}</div>`:''}</div>`;
// Local application UI: no browser history, page reload, zoom, save, print or dragging.
// Native WebView2 settings and AHK XButton hooks provide a second line of defence.
document.addEventListener('contextmenu',e=>e.preventDefault());
document.addEventListener('dragstart',e=>e.preventDefault());
document.addEventListener('dragover',e=>e.preventDefault());
document.addEventListener('drop',e=>e.preventDefault());
window.addEventListener('auxclick',e=>{if(e.button===3||e.button===4)e.preventDefault();},true);
window.addEventListener('mouseup',e=>{if(e.button===3||e.button===4)e.preventDefault();},true);
document.addEventListener('keydown',e=>{
 // Preserve editing (including Copy/Paste), macro commands and key-picker capture.
 if(keyPickerActive)return;
 const key=e.key.toLowerCase();
 const browserShortcut=(e.altKey&&['arrowleft','arrowright','home'].includes(key))
  || ((e.ctrlKey||e.metaKey)&&['r','p','s','l','+','-','=','0'].includes(key))
  || (key==='f5'||key==='f12'||(e.ctrlKey&&e.shiftKey&&['i','j'].includes(key)))
  || (key==='backspace'&&!e.target.closest('input,textarea,[contenteditable]'));
 if(browserShortcut)e.preventDefault();
},true);

function hotkeyModifiers(e){return (e.metaKey?'#':'')+(e.ctrlKey?'^':'')+(e.altKey?'!':'')+(e.shiftKey?'+':'');}
function isProtectedKey(combo){
 if(!combo||combo.includes('#'))return true;
 const b=combo.replace(/[\^!+]/g,'').toLowerCase();
 const ctrl=combo.includes('^'),alt=combo.includes('!'),shift=combo.includes('+');
 return b==='f9'
  ||(ctrl&&alt&&['r','esc','delete'].includes(b))
  ||(ctrl&&shift&&b==='esc')
  ||(alt&&['tab','f4','esc','space'].includes(b))
  ||(ctrl&&!alt&&!shift&&['d','z'].includes(b))
  ||(!ctrl&&!alt&&!shift&&['esc','tab','enter','backspace','delete','space','capslock','scrolllock','printscreen','appskey','pause'].includes(b))
  ||['lbutton','rbutton'].includes(b)
  ||(b.startsWith('wheel')&&!(ctrl||alt||shift))
  ||b.startsWith('browser_');
}
function keyName(e){
 const keys={Escape:'Esc',' ':'Space',ArrowUp:'Up',ArrowDown:'Down',ArrowLeft:'Left',ArrowRight:'Right',Delete:'Delete',Insert:'Insert',Backspace:'Backspace',PageUp:'PgUp',PageDown:'PgDn',Home:'Home',End:'End',Enter:'Enter',Tab:'Tab',CapsLock:'CapsLock',ScrollLock:'ScrollLock',Pause:'Pause',PrintScreen:'PrintScreen',ContextMenu:'AppsKey',AudioVolumeUp:'Volume_Up',AudioVolumeDown:'Volume_Down',AudioVolumeMute:'Volume_Mute',MediaPlayPause:'Media_Play_Pause',MediaStop:'Media_Stop',MediaTrackPrevious:'Media_Prev',MediaTrackNext:'Media_Next',BrowserBack:'Browser_Back',BrowserForward:'Browser_Forward',BrowserRefresh:'Browser_Refresh',BrowserStop:'Browser_Stop',BrowserSearch:'Browser_Search',BrowserFavorites:'Browser_Favorites',BrowserHome:'Browser_Home'};
 const num={NumpadAdd:'NumpadAdd',NumpadSubtract:'NumpadSub',NumpadMultiply:'NumpadMult',NumpadDivide:'NumpadDiv',NumpadDecimal:'NumpadDot',NumpadEnter:'NumpadEnter'};
 const punctuation={Backquote:'sc029',Minus:'sc00C',Equal:'sc00D',BracketLeft:'sc01A',BracketRight:'sc01B',Backslash:'sc02B',Semicolon:'sc027',Quote:'sc028',Comma:'sc033',Period:'sc034',Slash:'sc035',IntlBackslash:'sc056'};
 if(['Control','Alt','Shift','Meta','AltGraph','Process','Dead'].includes(e.key)||e.metaKey)return '';
 let k=num[e.code]||(/^(Numpad[0-9])$/.test(e.code)?e.code:null)||punctuation[e.code]||keys[e.key]||(/^(Key[A-Z])$/.test(e.code)?e.code.slice(3).toLowerCase():null)||(/^(Digit[0-9])$/.test(e.code)?e.code.slice(5):null)||e.key;
 if(k.length===1)k=k.toLowerCase();
 if(!/^(?:F(?:[1-9]|1[0-9]|2[0-4])|[a-z0-9]|sc(?:0(?:0[CD]|1[AB]|27|28|29|2B|33|34|35|56))|Numpad(?:[0-9]|Add|Sub|Mult|Div|Dot|Enter)|Space|Esc|Up|Down|Left|Right|Delete|Insert|Backspace|PgUp|PgDn|Home|End|Enter|Tab|CapsLock|ScrollLock|Pause|PrintScreen|AppsKey|Volume_(?:Up|Down|Mute)|Media_(?:Play_Pause|Stop|Prev|Next)|Browser_(?:Back|Forward|Refresh|Stop|Search|Favorites|Home))$/.test(k))return '';
 return hotkeyModifiers(e)+k;
}
function keyModal(mode){
 keyPickerActive=true;call('picker','on');
 const cap=mode==='new'?tr('Горячая клавиша нового макроса'):mode==='copy'?tr('Клавиша для копии'):tr('Сменить горячую клавишу');
 let current=mode==='rekey'?(selectedMacro()?.key||''):'';
 openModal(cap,loc`<label>Нажми клавишу, сочетание или боковую кнопку мыши:</label><div class="key-preview" id="key-preview">${esc(current?displayKey(current):tr('Нажми клавиши или боковую кнопку'))}</div><div class="hint">Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; F9 и Ctrl+Alt+R/Esc зарезервированы. Одиночная буква перехватывается во всех приложениях.</div>`,()=>{
  if(!current)return toast(tr('Сначала нажми допустимую клавишу или кнопку.'));
  if(isProtectedKey(current))return toast(tr('Эта клавиша зарезервирована. Выбери другую.'));
  closeModal();call(mode==='new'?'startRecording':mode,current);
 },{okText:tr('Подтвердить')});
 const setKey=v=>{if(!v||!$('#key-preview'))return;
  if(isProtectedKey(v))return toast(tr('Системная или служебная клавиша: выбери другую.'));
  current=v;$('#key-preview').textContent=displayKey(v);
 };
 function capture(e){if(!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
  if(!e.ctrlKey&&!e.altKey&&!e.metaKey&&(e.key==='Tab'||e.key==='Escape'))return;
  e.preventDefault();e.stopPropagation();setKey(keyName(e));
 }
 function captureMouse(e){if(!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
  // Standard left/right buttons are needed to operate the dialog.
  if(e.button===1||e.button===3||e.button===4){e.preventDefault();e.stopPropagation();setKey(hotkeyModifiers(e)+({1:'MButton',3:'XButton1',4:'XButton2'}[e.button]));}
 }
 function captureWheel(e){if(!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
  if(!e.ctrlKey&&!e.altKey&&!e.shiftKey)return;
  e.preventDefault();e.stopPropagation();setKey(hotkeyModifiers(e)+(e.deltaY<0?'WheelUp':'WheelDown'));
 }
 function suppressMouseNavigation(e){
  if(!keyPickerActive||!$('#overlay').classList.contains('visible'))return;
  if(e.button===3||e.button===4){e.preventDefault();e.stopImmediatePropagation();}
 }
 keyCaptureListener=capture;keyMouseCaptureListener=captureMouse;keyMouseReleaseListener=suppressMouseNavigation;keyWheelCaptureListener=captureWheel;
 window.addEventListener('keydown',capture,true);
 window.addEventListener('mousedown',captureMouse,true);
 window.addEventListener('mouseup',suppressMouseNavigation,true);
 window.addEventListener('auxclick',suppressMouseNavigation,true);
 window.addEventListener('wheel',captureWheel,{capture:true,passive:false});
 // AHK consumes XButton events before Chromium; it supplies capturedHotkey.
 window.__applyCapturedMouseKey=setKey;
}

function delayModal(){const selectedRows=new Set(selection);const selected=S.steps.filter(s=>selectedRows.has(s.n));if(!selected.length){toast(tr('Сначала выдели один или несколько шагов.'));return;}const same=selected.every(s=>s.delay===selected[0].delay);openModal(selected.length===1?tr('Изменить паузу'):tr('Массовое изменение пауз'),loc`<label for="delay-input">Пауза ПЕРЕД ${selected.length===1?tr('шагом №')+selected[0].n:selected.length+tr(' выбранными шагами')}</label><div class="inlineform"><input type="number" id="delay-input" min="0" max="600000" value="${same?selected[0].delay:''}" placeholder="мс"> мс</div><div class="inset">1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.</div>`,()=>{const raw=$('#delay-input').value.trim();if(!/^\d+$/.test(raw))return toast(tr('Введи задержку от 0 до 600000 мс'));const val=Number(raw);if(!Number.isInteger(val)||val>600000)return toast(tr('Нужна задержка от 0 до 600000 мс'));call('delay',val);closeModal()},{okText:tr('Применить')})}
function clickModal(step){
 if(!step||!['click','wheel'].includes(step.type))return toast(tr('Выбери клик или прокрутку мыши.'));
 const buttons=[['LButton',tr('Левая кнопка')],['RButton',tr('Правая кнопка')],['MButton',tr('Средняя кнопка')],['WheelUp',tr('Колесо вверх')],['WheelDown',tr('Колесо вниз')]];
 openModal(tr('Редактирование шага №')+step.n,loc`<div class="form-row"><label for="edit-x">Координата X:</label><input id="edit-x" type="number" step="1" value="${step.x}"></div><div class="form-row"><label for="edit-y">Координата Y:</label><input id="edit-y" type="number" step="1" value="${step.y}"></div><div class="form-row"><label for="edit-button">Действие мыши:</label><select id="edit-button">${buttons.map(([v,label])=>loc`<option value="${v}" ${step.button===v?'selected':''}>${label}</option>`).join('')}</select></div><div class="form-row"><label for="edit-delay">Пауза ПЕРЕД шагом, мс:</label><input id="edit-delay" type="number" min="0" max="600000" step="1" value="${step.delay}"></div><div class="inset">Здесь меняются направление прокрутки или кнопка, координаты и пауза одного шага. Для нескольких пауз используй «Изменить паузы».</div>`,()=>{
   const x=$('#edit-x').value.trim(),y=$('#edit-y').value.trim(),d=$('#edit-delay').value.trim(),b=$('#edit-button').value;
   if(!/^-?\d+$/.test(x)||! /^-?\d+$/.test(y)||! /^\d+$/.test(d))return toast(tr('Координаты должны быть целыми числами, пауза — неотрицательной.'));
   if(![x,y].every(v=>Math.abs(Number(v))<=100000)||Number(d)>600000)return toast(tr('Координаты: -100000…100000; пауза: 0…600000 мс.'));
   call('editClick',step.n,x,y,b,d);
 },{okText:tr('Применить')});
}
function imageModal(kind, original=null){if(kind!=='wait_image')return toast(tr('Клик по изображению удалён. Удали старый шаг и запиши обычный клик.'));let editing=!!original, path=original?.image||'',timeout=original?.timeout??10000,variation=original?.variation??0,delay=original?.delay??0;const title=tr('Ожидание изображения');
 openModal(editing?tr('Настроить: ')+title:title,loc`<div class="form-row"><label for="img-path">Файл изображения:</label><div class="fileline"><input type="text" id="img-path" placeholder="PNG, BMP или JPG" value="${esc(path)}"><button id="browse" type="button">Обзор...</button></div><div class="image-preview" id="image-preview"><span class="fallback">Предпросмотр образца</span></div><div class="image-check"><button id="img-test" type="button">Проверить изображение</button><span>Окно временно скроется. Клик не выполняется.</span></div></div><div class="form-row"><label for="img-timeout">Максимальное ожидание:</label><div class="inlineform"><input id="img-timeout" type="number" min="0" max="60000" value="${timeout}"> мс</div><div class="hint">0 — однократная проверка, максимум 60 000 мс</div></div><div class="form-row"><label for="img-variation">Допуск цвета (0–255):</label><div class="inlineform"><input id="img-variation" type="number" min="0" max="255" value="${variation}"> / 255</div></div><div class="form-row"><label for="img-delay">Пауза перед шагом:</label><div class="inlineform"><input id="img-delay" type="number" min="0" max="600000" value="${delay}"> мс</div></div><div class="inset">${tr('Если изображение не появится за отведённое время, макрос остановится.')}</div>`,()=>{
  const p=$('#img-path').value.trim(),tRaw=$('#img-timeout').value.trim(),vRaw=$('#img-variation').value.trim(),dRaw=$('#img-delay').value.trim();
  if(![tRaw,vRaw,dRaw].every(x=>/^\d+$/.test(x)))return toast(tr('Все числовые поля должны быть заполнены целыми числами'));
  const t=Number(tRaw),v=Number(vRaw),d=Number(dRaw);if(!p)return toast(tr('Выбери файл изображения'));if(![t,v,d].every(Number.isInteger)||t<0||t>60000||v<0||v>255||d<0||d>600000)return toast(tr('Проверь числовые значения'));call('imageSave',kind,p,t,v,d,original?.n||0);
 },{wide:true,okText:tr('Сохранить')});
 $('#browse').onclick=()=>call('browseImage');$('#img-test').onclick=()=>call('testImage',$('#img-path').value.trim(),$('#img-variation').value);if(path)call('previewImage',path);
}
function modalConfirm(title,text,fn){openModal(title,loc`<p style="line-height:1.5">${esc(text)}</p>`,()=>{fn();closeModal()},{okText:tr('Подтвердить')})}
function action(action){closeMenus();const busy=S.recording||S.playing;const m=selectedMacro();const reason=unavailableReason(action,m);if(reason)return toast(tr(reason),'warning');if(action==='new'){if(busy)return toast(tr('Сначала заверши текущую запись или воспроизведение.'));return keyModal('new');}if(action==='finish')return call('finishRecording');if(action==='cancelRecord')return call('cancelRecording');if(action==='stop')return call('stop');if(action==='help')return call('help');
 if(action==='about')return openModal(tr('О программе'),loc`<p><strong>MouseMacro Manager</strong></p><p>Версия: <strong>${esc(S.version||'—')}</strong></p><p>Локальная программа на AutoHotkey v2 + WebView2.</p><p>Обновления загружаются из репозитория Gh0StCK/MouseMacro-Manager на GitHub. Макросы и изображения не заменяются.</p>`,null,{noOK:true,cancelText:tr('Закрыть')});
 if(action==='checkUpdate'){if(busy)return toast(tr('Сначала заверши запись или воспроизведение.'));openModal(tr('Проверка обновлений'),tr('<p>Проверяю доступные версии на GitHub…</p>'),null,{noOK:true});return call('checkUpdate');}
 if(action==='exit')return modalConfirm(tr('Выход'),tr('Завершить программу? Во время записи лучше сначала сохранить её сочетанием Ctrl+Alt+R.'),()=>call('exit'));
 if(action==='undoStep'){if(busy)return toast(tr('Сначала закончи запись или воспроизведение.'));return call('undoStep');}
 if(!m)return toast(tr('Выбери макрос слева'));if(busy)return toast(tr('Сначала закончи запись или воспроизведение.'));
 if(action==='play')return call('play');if(action==='rename')return openModal(tr('Переименовать макрос'),fld(tr('Название:'),'name',m.name),()=>{let v=$('#name').value.trim();if(!v)return toast(tr('Название не может быть пустым'));call('rename',v);closeModal()});
 if(action==='rekey')return keyModal('rekey');if(action==='copy')return keyModal('copy');if(action==='deleteMacro')return modalConfirm(tr('Удалить макрос?'),tr('Будет удалён «')+m.name+tr('» вместе со всеми ')+m.count+tr(' шагами.'),()=>call('deleteMacro'));
 if(action==='addClicks')return call('recordExtra');if(action==='wait_image'){if(selection.length>1)return toast(tr('Для вставки выбери один шаг или сними выделение.'));return imageModal(action)}
 if(action==='editStep'){if(selection.length!==1)return toast(tr('Выбери один шаг.'));const st=S.steps.find(s=>s.n===selection[0]);if(!st)return toast(tr('Шаг не найден.'));if(st.type==='click'||st.type==='wheel')return clickModal(st);if(st.type==='wait_image')return imageModal('wait_image',st);return toast(tr('Клик по изображению удалён. Удали этот устаревший шаг или запиши обычный клик.'));}
 if(action==='duplicateStep'){if(!selection.length)return toast(tr('Сначала выдели один или несколько шагов'));return call('duplicateStep');}
 if(action==='delay')return delayModal();if(action==='selectAll'){selection=selection.length===S.steps.length?[]:S.steps.map(s=>s.n);anchor=selection.length?selection[0]:0;call('selectSteps',selection.join(','));return render()}
 if(action==='moveUp'||action==='moveDown'){if(selection.length!==1)return toast(tr('Для перемещения выбери один шаг'));return call(action)}
 if(action==='deleteStep'){if(!selection.length)return toast(tr('Сначала выдели шаги для удаления'));if(selection.length===S.steps.length)return toast(tr('Нельзя удалить все шаги: удали макрос целиком'));if(selection.length>1)return modalConfirm(tr('Удалить выбранные шаги?'),tr('Будут удалены ')+selection.length+tr(' шагов. Паузы удалённых шагов перейдут к следующим оставшимся шагам.'),()=>call('deleteStep'));return call('deleteStep')}
}
document.addEventListener('click',e=>{const menuBtn=e.target.closest('[data-menu]');if(menuBtn){const owner=menuBtn.closest('.menu-wrap');const was=owner.classList.contains('open');closeMenus();owner.classList.toggle('open',!was);return}const row=e.target.closest('[data-id]');if(row){selection=[];anchor=0;call('selectMacro',row.dataset.id);return}const step=e.target.closest('[data-row]');if(step){const n=Number(step.dataset.row);if(e.shiftKey&&anchor){const low=Math.min(anchor,n),high=Math.max(anchor,n);selection=S.steps.filter(s=>s.n>=low&&s.n<=high).map(s=>s.n)}else if(e.ctrlKey){selection=selection.includes(n)?selection.filter(x=>x!==n):[...selection,n];anchor=n}else{selection=[n];anchor=n}call('selectSteps',selection.join(','));render();return}const actionBtn=e.target.closest('[data-action]');if(actionBtn&&!actionBtn.disabled){action(actionBtn.dataset.action);return}if(!e.target.closest('.menu-wrap'))closeMenus()});
$('#repeat').addEventListener('change',()=>{const v=Number($('#repeat').value);if(!Number.isInteger(v)||v<1||v>1000){toast(tr('Повторы: от 1 до 1000'),'warning');$('#repeat').value=selectedMacro()?.repeat||1;return}call('repeat',v)});
$('#step-list').addEventListener('dblclick',e=>{const row=e.target.closest('[data-row]');if(!row)return;const n=Number(row.dataset.row);selection=[n];anchor=n;call('selectSteps',String(n));render();delayModal()});
languageSelect.addEventListener('change',()=>{
 const next=languageSelect.value==='en'?'en':'ru';
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){languageSelect.value=interfaceLanguage;return;}
 if(host){languageSelect.value=interfaceLanguage;call('setLanguage',next);}
 else{applyInterfaceLanguage(next);render();}
});
if(host){window.chrome.webview.addEventListener('message',e=>{const d=e.data;if(!d)return;if(d.type==='state'){const old=S.selected;S=d;applyInterfaceLanguage(S.language);if(old!==S.selected||JSON.stringify(selection)!==JSON.stringify(S.rows)){selection=S.rows.slice();anchor=selection.length?selection[selection.length-1]:0}render()}else if(d.type==='activity'){activityState=d;refreshActivity()}else if(d.type==='toast')toast(d.text,d.kind||'info');else if(d.type==='updateCheck'){if(d.status==='available')openModal(tr('Доступно обновление'),loc`<p>Текущая версия: <strong>${esc(d.installed)}</strong></p><p>Новая версия: <strong>${esc(d.version)}</strong></p><p>После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова. Пользовательские макросы и изображения сохранятся.</p>`,()=>{call('applyUpdate');closeModal()},{okText:tr('Установить обновление')});else if(d.status==='latest')openModal(tr('Обновлений нет'),loc`<p>Установлена актуальная версия <strong>${esc(d.installed)}</strong>.</p>`,null,{noOK:true});else openModal(tr('Не удалось проверить обновления'),loc`<p>${esc(d.message||tr('Проверь подключение к интернету и попробуй ещё раз.'))}</p>`,null,{noOK:true});}else if(d.type==='closeModal')closeModal();else if(d.type==='openHotkeyPicker'){
 const mode=String(d.mode||'');
 if(!['new','copy','rekey'].includes(mode))return;
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){
  toast(tr('Сначала заверши текущую операцию и закрой открытое окно.'));
  return;
 }
 keyModal(mode);
}else if(d.type==='capturedHotkey'){if(keyPickerActive&&window.__applyCapturedMouseKey)window.__applyCapturedMouseKey(d.key)}else if(d.type==='imagePicked'){previewPath=d.path;previewData=d.preview;if($('#img-path'))$('#img-path').value=previewPath;if($('#image-preview'))$('#image-preview').innerHTML=previewData?loc`<img src="${esc(previewData)}" alt="Образец">`:tr('<span class="fallback">Изображение выбрано</span>')}});call('ready')}
render();
