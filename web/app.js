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
  "Кнопка мыши:": "Mouse button:",
  "Левая": "Left",
  "Правая": "Right",
  "Средняя": "Middle",
  "Пауза перед шагом:": "Delay before step:",
  "Если изображение не найдено, клик будет пропущен.": "If the image is not found, the click will be skipped.",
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
  " · Всего: ": " · Total: ",
  "Длительность: ": "Duration: ",
  "Зависит от изображения": "Depends on image search",
  "Расчётное время всех повторов без учёта системных задержек.": "Estimated time for all repeats, excluding system overhead.",
  "Время зависит от появления изображения; возможна остановка по тайм-ауту.": "Duration depends on when the image appears; playback may stop on timeout.",
  "Выбери макрос.": "Select a macro.",
  "Сначала останови текущую операцию.": "Finish the current operation first.",
  "Выдели один шаг.": "Select one step.",
  "Выдели хотя бы один шаг.": "Select at least one step.",
  "Шаг уже первый.": "Step is already first.",
  "Шаг уже последний.": "Step is already last.",
  "Нет изменений для отмены.": "No changes to undo.",
  "Достигнут предел 10 000 шагов.": "The 10,000-step limit was reached.",
  "Достигнут предел 1 000 макросов.": "The 1,000-macro limit was reached.",
  "Записать новый макрос (Ctrl+Alt+R)": "Record a new macro (Ctrl+Alt+R)",
  "Сохранить текущую запись (Ctrl+Alt+R)": "Save current recording (Ctrl+Alt+R)",
  "Отменить запись без сохранения (Ctrl+Alt+Esc)": "Discard recording (Ctrl+Alt+Esc)",
  "Запустить выбранный макрос": "Run the selected macro",
  "Добавить действия после выделенного шага или в конец": "Record actions after the selected step or at the end",
  "Вставить ожидание появления изображения": "Insert a wait-for-image step",
  "Дублировать выделенные шаги (Ctrl+D)": "Duplicate selected steps (Ctrl+D)",
  "Изменить задержки выделенных шагов": "Edit delays of selected steps",
  "Редактировать выбранный шаг": "Edit the selected step",
  "Удалить выделенные шаги": "Delete selected steps",
  "Выделить все шаги (Ctrl/Shift — выбор нескольких строк)": "Select all steps (Ctrl/Shift to select multiple rows)",
  "Число выполнений всей последовательности (1–1000)": "Number of complete sequence runs (1–1000)",
  "Записано действий: ": "Recorded actions: ",
  "Выполняется: ": "Playing: ",
  "Повтор ": "Repeat ",
  "Шаг ": "Step ",
  " из ": " of ",
  "Завершено действий: ": "Completed actions: ",
  "Успешно: ": "Success: ",
  "Внимание: ": "Warning: ",
  "Ошибка: ": "Error: ",
  " сек.": " s",
  " мин.": " min",
  " ч.": " h",
  "Идёт запись": "Recording",
  "Ожидание изображения (время неизвестно)": "Wait for image (duration unknown)",
  "Макрос содержит устаревшие шаги.": "Macro contains obsolete steps.",
  "Снять выделение — Ctrl+щелчок по строке.": "Ctrl-click a row to clear its selection."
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
let lastMacroMarkup = null;
let modalReturnFocus = null;
let operationProgress = null;
let lastStepMarkup = null; // Preserve row DOM between clicks so dblclick can fire.
const host = !!(window.chrome && window.chrome.webview && window.chrome.webview.hostObjects);
function call(cmd,...args){if(!host){toast(tr('Демонстрационный режим HTML: открой через AHK.'),'info');return;}try{window.chrome.webview.hostObjects.sync.Action(cmd,...args.map(x=>String(x??'')));}catch(e){toast(tr('Ошибка связи с AHK: ')+e.message,'error');}}
function toast(txt, level='warning'){
 const t=$('#toast');
 const prefix={success:tr('Успешно: '),warning:tr('Внимание: '),error:tr('Ошибка: '),info:''};
 const kind=Object.hasOwn(prefix,level)?level:'info';
 t.dataset.level=kind;
 t.textContent=prefix[kind]+txt;
 t.style.display='block';
 clearTimeout(toast.timer);
 toast.timer=setTimeout(()=>t.style.display='none',kind==='error'?7000:4000);
}
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
function selectedMacro(){return S.macros.find(m=>m.id===S.selected)}
function displayKey(k){const raw=String(k||'');const names={'^':'Ctrl','!':'Alt','+':'Shift','#':'Win'};let i=0,parts=[];while(i<raw.length&&names[raw[i]])parts.push(names[raw[i++]]);return [...parts,raw.slice(i)].filter(Boolean).join(' + ')}
// Keep explanatory labels and availability rules in one place.
function actionHint(action, macro, busy) {
 const n=selection.length, count=S.steps.length;
 const single=n===1, row=single?selection[0]:0;
 const hints={
  new:'Записать новый макрос (Ctrl+Alt+R)',finish:'Сохранить текущую запись (Ctrl+Alt+R)',
  cancelRecord:'Отменить запись без сохранения (Ctrl+Alt+Esc)',play:'Запустить выбранный макрос',
  addClicks:'Добавить действия после выделенного шага или в конец',wait_image:'Вставить ожидание появления изображения',
  duplicateStep:'Дублировать выделенные шаги (Ctrl+D)',delay:'Изменить задержки выделенных шагов',
  editStep:'Редактировать выбранный шаг',deleteStep:'Удалить выделенные шаги',
  selectAll:'Выделить все шаги (Ctrl/Shift — выбор нескольких строк)',moveUp:'Поднять шаг',moveDown:'Опустить шаг',
  undoStep:'Отменить последнее изменение шагов (Ctrl+Z)'
 };
 let reason='';
 if(['help','about','exit'].includes(action)) {}
 else if(action==='finish'||action==='cancelRecord'){if(!S.recording)reason='Сначала останови текущую операцию.';}
 else if(action==='stop'){if(!S.playing)reason='Сначала останови текущую операцию.';}
 else if(busy)reason='Сначала останови текущую операцию.';
 else if(action==='new'||action==='checkUpdate'){if(action==='new'&&S.macros.length>=1000)reason='Достигнут предел 1 000 макросов.';}
 else if(action==='undoStep'){if(!S.canUndo)reason='Нет изменений для отмены.';}
 else if(!macro)reason='Выбери макрос.';
 else if(action==='copy'&&S.macros.length>=1000)reason='Достигнут предел 1 000 макросов.';
 else if(action==='addClicks'||action==='wait_image'){
  if(n>1)reason='Для вставки выбери один шаг или сними выделение.';
  else if(count>=10000)reason='Достигнут предел 10 000 шагов.';
 }else if(['editStep','moveUp','moveDown'].includes(action)){
  if(!single)reason='Выдели один шаг.';
  else if(action==='moveUp'&&row===1)reason='Шаг уже первый.';
  else if(action==='moveDown'&&row===count)reason='Шаг уже последний.';
  else if(action==='editStep'&&S.steps.find(s=>s.n===row)?.type==='image_click')reason='Макрос содержит устаревшие шаги.';
 }else if(['duplicateStep','delay','deleteStep'].includes(action)){
  if(!n)reason='Выдели хотя бы один шаг.';
  else if(action==='deleteStep'&&n===count)reason='Нельзя удалить все шаги: удали макрос целиком';
  else if(action==='duplicateStep'&&count+n>10000)reason='Достигнут предел 10 000 шагов.';
 }else if(action==='selectAll'&&!count)reason='Шагов пока нет';
 return {disabled:!!reason,title:tr(reason||hints[action]||'')};
}
function formatDuration(ms){
 const seconds=ms/1000;
 const nf=new Intl.NumberFormat(interfaceLanguage,{maximumFractionDigits:1});
 if(seconds<60)return nf.format(seconds)+tr(' сек.');
 if(seconds<3600)return nf.format(seconds/60)+tr(' мин.');
 return nf.format(seconds/3600)+tr(' ч.');
}
function renderProgress(){
 const p=operationProgress, group=$('#operation-progress'), bar=$('#progress-bar'), label=$('#progress-label');
 const recording=S.recording,playing=S.playing;
 group.hidden=!(recording||playing);
 bar.hidden=!playing;
 let value='';
 if(recording)value=tr('Записано действий: ')+(p?.recorded??0);
 else if(playing&&p?.playing){
  value=tr('Выполняется: ')+p.name+' · '+tr('Повтор ')+p.repeat+tr(' из ')+p.repeats+' · '+tr('Шаг ')+p.step+tr(' из ')+p.steps;
  bar.max=Math.max(1,p.repeats*p.steps);
  bar.value=Math.max(0,(p.repeat-1)*p.steps+p.completed);
  bar.setAttribute('aria-label',tr('Завершено действий: ')+bar.value+tr(' из ')+bar.max);
 }else if(playing){bar.max=1;bar.value=0;}
 label.textContent=value;
 label.title=value;
}
function render(){
 $('#macro-count').textContent=S.macros.length;
 const tableKey=S.dataKey==null?null:S.dataKey+'|'+interfaceLanguage;
 if(tableKey===null||tableKey!==lastTableDataKey){
  const macroMarkup=S.macros.length?S.macros.map(m=>loc`<tr data-id="${m.id}" tabindex="0"><td title="${esc(m.name)}">${esc(m.name)}</td><td title="${esc(displayKey(m.key))}">${esc(displayKey(m.key))}</td><td>${m.count}</td></tr>`).join(''):tr('<tr class="placeholder"><td colspan="3">Макросов пока нет — нажми «Записать»</td></tr>');
  if(macroMarkup!==lastMacroMarkup){$('#macro-list').innerHTML=macroMarkup;lastMacroMarkup=macroMarkup;}
  // Refresh row markup only when step contents change, not when selection changes.
  // Replacing <tr> after the first click prevents a normal browser dblclick.
  const stepMarkup=S.steps.length?S.steps.map(s=>loc`<tr data-row="${s.n}" tabindex="0"><td title="${s.n}">${s.n}</td><td title="${esc(s.detail)}">${esc(s.detail)}</td><td title="${s.delay} мс">${s.delay} мс</td></tr>`).join(''):'<tr class="placeholder"><td colspan="3">'+(selectedMacro()?tr('Шагов пока нет'):tr('Выбери макрос слева'))+'</td></tr>';
  if(stepMarkup!==lastStepMarkup){$('#step-list').innerHTML=stepMarkup;lastStepMarkup=stepMarkup;}
  lastTableDataKey=tableKey;
 }
 const macroRows=[...$('#macro-list').querySelectorAll('tr[data-id]')];
 macroRows.forEach((row,i)=>{
  const active=Number(row.dataset.id)===S.selected;
  row.classList.toggle('selected',active);
  row.tabIndex=active||(!S.selected&&i===0)?0:-1;
 });
 const selectedRows=new Set(selection);
 $('#step-list').querySelectorAll('tr[data-row]').forEach((row,i)=>{
  const active=selectedRows.has(Number(row.dataset.row));
  row.classList.toggle('selected',active);
  row.tabIndex=Number(row.dataset.row)===(selection[0]??1)?0:-1;
 });
 const macro=selectedMacro(),busy=S.recording||S.playing;
 languageSelect.disabled=!!busy;
 $('#step-title').textContent=tr('Шаги макроса:')+' '+(macro?macro.name:'—');
 $('#step-title').title=$('#step-title').textContent;
 $('#step-counter').textContent=macro?tr('Шагов: ')+S.steps.length:'';
 $('#step-selection').textContent=macro?tr('Выделено: ')+selection.length:'';
 $('#step-selection').title=tr('Снять выделение — Ctrl+щелчок по строке.');
 const duration=$('#step-duration');
 duration.textContent=macro&&Number.isFinite(S.durationMs)?tr('Длительность: ')+(S.durationMs<0?tr('Зависит от изображения'):'≈ '+formatDuration(S.durationMs)):'';
 duration.title=tr(S.durationMs<0?'Время зависит от появления изображения; возможна остановка по тайм-ауту.':'Расчётное время всех повторов без учёта системных задержек.');
 if(document.activeElement!==$('#repeat')) $('#repeat').value=macro?macro.repeat:1;
 $('#repeat').disabled=!macro||busy;
 $('#lamp').className='state-lamp'+(S.recording?' recording':S.playing?' playing':'');
 $('#status').textContent=S.status||tr('Готово');
 $('#status').title=$('#status').textContent;
 $('#repeat').title=tr('Число выполнений всей последовательности (1–1000)');
 $('#record').innerHTML=S.recording?tr('<span class="dot">●</span> Сохранить запись'):tr('<span class="dot">●</span> Записать');
 $('#record').dataset.action=S.recording?'finish':'new';
 $('#record-cancel').hidden=!S.recording;
 document.querySelectorAll('[data-action]').forEach(b=>{
  const info=actionHint(b.dataset.action,macro,busy);
  b.disabled=info.disabled;
  b.title=info.title||b.textContent.trim();
 });
 $('#side-status').textContent='v'+(S.version||'—')+' • '+(S.playing?tr('F9 — остановить воспроизведение'):S.recording?tr('Ctrl+Alt+R — сохранить • Ctrl+Alt+Esc — отменить'):tr('Ctrl+Alt+R — запись • F9 — стоп'));
 $('#side-status').title=$('#side-status').textContent;
 renderProgress();
}
function closeMenus(){document.querySelectorAll('.menu-wrap.open').forEach(x=>x.classList.remove('open'))}
function openModal(title,html,onOK,opt={}){if(!$('#overlay').classList.contains('visible'))modalReturnFocus=document.activeElement;modalAction=onOK;previewPath='';previewData='';$('#modal-title').textContent=title;$('#modal-content').innerHTML=html;$('#modal').classList.toggle('wide',!!opt.wide);$('#modal-ok').textContent=opt.okText||tr('Сохранить');$('#modal-ok').style.display=opt.noOK?'none':'';$('#modal-cancel').textContent=opt.cancelText||tr('Отмена');$('#overlay').classList.add('visible');setTimeout(()=>{
 if(!$('#overlay').classList.contains('visible'))return;
 const initial=$('#modal-content').querySelector('input:not([type=hidden]),select')||$('#modal-cancel');
 initial.focus();
},0)}
function closeModal(){if(keyCaptureListener){window.removeEventListener('keydown',keyCaptureListener,true);keyCaptureListener=null;}if(keyMouseCaptureListener){window.removeEventListener('mousedown',keyMouseCaptureListener,true);keyMouseCaptureListener=null;}if(keyMouseReleaseListener){window.removeEventListener('mouseup',keyMouseReleaseListener,true);window.removeEventListener('auxclick',keyMouseReleaseListener,true);keyMouseReleaseListener=null;}if(keyWheelCaptureListener){window.removeEventListener('wheel',keyWheelCaptureListener,true);keyWheelCaptureListener=null;}if(keyPickerActive){keyPickerActive=false;call('picker','off');}window.__applyCapturedMouseKey=null;modalAction=null;const wasOpen=$('#overlay').classList.contains('visible');$('#overlay').classList.remove('visible');if(wasOpen&&modalReturnFocus?.isConnected&&!modalReturnFocus.disabled)modalReturnFocus.focus();modalReturnFocus=null}
$('#close-modal').onclick=closeModal;$('#modal-cancel').onclick=closeModal;$('#modal-ok').onclick=()=>{if(modalAction)modalAction()};
$('#overlay').addEventListener('click',e=>{if(e.target===$('#overlay'))closeModal()});
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'){closeMenus();closeModal();}
 if(e.key==='Tab'&&$('#overlay').classList.contains('visible')&&!keyPickerActive){
  const focusable=[...$('#modal').querySelectorAll('button,input,select,textarea,[tabindex]')].filter(el=>!el.disabled&&el.tabIndex>=0&&el.getClientRects().length);
  if(!focusable.length)return;
  const first=focusable[0],last=focusable[focusable.length-1];
  if(!focusable.includes(document.activeElement)||(!e.shiftKey&&document.activeElement===last)||(e.shiftKey&&document.activeElement===first)){
   e.preventDefault();(e.shiftKey?last:first).focus();
  }
 }
});
// One tab stop per table; arrows navigate rows and Enter/Space activate a row.
document.addEventListener('keydown',e=>{
 if($('#overlay').classList.contains('visible')||S.recording||S.playing||e.ctrlKey||e.altKey||e.metaKey)return;
 const row=e.target.closest('tr[data-id],tr[data-row]');
 if(!row)return;
 if(e.key==='Enter'||e.key===' '){e.preventDefault();row.click();return;}
 if(!['ArrowUp','ArrowDown','Home','End'].includes(e.key))return;
 const rows=[...row.parentElement.querySelectorAll('tr[data-id],tr[data-row]')];
 const i=rows.indexOf(row),next=e.key==='Home'?0:e.key==='End'?rows.length-1:Math.max(0,Math.min(rows.length-1,i+(e.key==='ArrowUp'?-1:1)));
 e.preventDefault();
 rows.forEach(r=>r.tabIndex=-1);
 rows[next].tabIndex=0;
 rows[next].focus();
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
  e.preventDefault();e.stopPropagation();if(e.key==='Escape'&&!e.ctrlKey&&!e.altKey&&!e.shiftKey&&!e.metaKey){closeModal();return;}setKey(keyName(e));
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

function delayModal(){const selectedRows=new Set(selection);const selected=S.steps.filter(s=>selectedRows.has(s.n));if(!selected.length){toast(tr('Сначала выдели один или несколько шагов.'));return;}const same=selected.every(s=>s.delay===selected[0].delay);openModal(selected.length===1?tr('Изменить паузу'):tr('Массовое изменение пауз'),loc`<label>Пауза ПЕРЕД ${selected.length===1?tr('шагом №')+selected[0].n:selected.length+tr(' выбранными шагами')}</label><div class="inlineform"><input type="number" id="delay-input" min="0" max="600000" value="${same?selected[0].delay:''}" placeholder="мс"> мс</div><div class="inset">1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.</div>`,()=>{const raw=$('#delay-input').value.trim();if(!/^\d+$/.test(raw))return toast(tr('Введи задержку от 0 до 600000 мс'));const val=Number(raw);if(!Number.isInteger(val)||val>600000)return toast(tr('Нужна задержка от 0 до 600000 мс'));call('delay',val);closeModal()},{okText:tr('Применить')})}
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
 openModal(editing?tr('Настроить: ')+title:title,loc`<div class="form-row"><label>Файл изображения:</label><div class="fileline"><input type="text" id="img-path" placeholder="PNG, BMP или JPG" value="${esc(path)}"><button id="browse" type="button">Обзор...</button></div><div class="image-preview" id="image-preview"><span class="fallback">Предпросмотр образца</span></div><div class="image-check"><button id="img-test" type="button">⌕ Проверить изображение</button><span>Окно временно скроется. Клик не выполняется.</span></div></div><div class="form-row"><label>Максимальное ожидание:</label><div class="inlineform"><input id="img-timeout" type="number" min="0" max="60000" value="${timeout}"> мс</div><div class="hint">0 — однократная проверка, максимум 60 000 мс</div></div><div class="form-row"><label>Допуск цвета (0–255):</label><div class="inlineform"><input id="img-variation" type="number" min="0" max="255" value="${variation}"> / 255</div></div><div class="form-row"><label>Пауза перед шагом:</label><div class="inlineform"><input id="img-delay" type="number" min="0" max="600000" value="${delay}"> мс</div></div><div class="inset">${tr('Если изображение не появится за отведённое время, макрос остановится.')}</div>`,()=>{
  const p=$('#img-path').value.trim(),tRaw=$('#img-timeout').value.trim(),vRaw=$('#img-variation').value.trim(),dRaw=$('#img-delay').value.trim();
  if(![tRaw,vRaw,dRaw].every(x=>/^\d+$/.test(x)))return toast(tr('Все числовые поля должны быть заполнены целыми числами'));
  const t=Number(tRaw),v=Number(vRaw),d=Number(dRaw);if(!p)return toast(tr('Выбери файл изображения'));if(![t,v,d].every(Number.isInteger)||t<0||t>60000||v<0||v>255||d<0||d>600000)return toast(tr('Проверь числовые значения'));call('imageSave',kind,p,t,v,d,original?.n||0);
 },{wide:true,okText:tr('Сохранить')});
 $('#browse').onclick=()=>call('browseImage');$('#img-test').onclick=()=>call('testImage',$('#img-path').value.trim(),$('#img-variation').value);if(path)call('previewImage',path);
}
function modalConfirm(title,text,fn){openModal(title,loc`<p style="line-height:1.5">${esc(text)}</p>`,()=>{fn();closeModal()},{okText:tr('Подтвердить')})}
function action(action){closeMenus();const busy=S.recording||S.playing;const m=selectedMacro();const info=actionHint(action,m,busy);if(info.disabled)return toast(info.title);if(action==='new'){if(busy)return toast(tr('Сначала заверши текущую запись или воспроизведение.'));return keyModal('new');}if(action==='finish')return call('finishRecording');if(action==='cancelRecord')return call('cancelRecording');if(action==='stop')return call('stop');if(action==='help')return call('help');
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
 if(action==='delay')return delayModal();if(action==='selectAll'){selection=S.steps.map(s=>s.n);call('selectSteps',selection.join(','));return render()}
 if(action==='moveUp'||action==='moveDown'){if(selection.length!==1)return toast(tr('Для перемещения выбери один шаг'));return call(action)}
 if(action==='deleteStep'){if(!selection.length)return toast(tr('Сначала выдели шаги для удаления'));if(selection.length===S.steps.length)return toast(tr('Нельзя удалить все шаги: удали макрос целиком'));if(selection.length>1)return modalConfirm(tr('Удалить выбранные шаги?'),tr('Будут удалены ')+selection.length+tr(' шагов. Паузы удалённых шагов перейдут к следующим оставшимся шагам.'),()=>call('deleteStep'));return call('deleteStep')}
}
document.addEventListener('click',e=>{const menuBtn=e.target.closest('[data-menu]');if(menuBtn){const owner=menuBtn.closest('.menu-wrap');const was=owner.classList.contains('open');closeMenus();owner.classList.toggle('open',!was);return}const row=e.target.closest('[data-id]');if(row){if(S.recording||S.playing)return;selection=[];anchor=0;call('selectMacro',row.dataset.id);return}const step=e.target.closest('[data-row]');if(step){if(S.recording||S.playing)return;const n=Number(step.dataset.row);if(e.shiftKey&&anchor){const low=Math.min(anchor,n),high=Math.max(anchor,n);selection=S.steps.filter(s=>s.n>=low&&s.n<=high).map(s=>s.n)}else if(e.ctrlKey){selection=selection.includes(n)?selection.filter(x=>x!==n):[...selection,n];anchor=n}else{selection=[n];anchor=n}call('selectSteps',selection.join(','));render();return}const actionBtn=e.target.closest('[data-action]');if(actionBtn&&!actionBtn.disabled){action(actionBtn.dataset.action);return}if(!e.target.closest('.menu-wrap'))closeMenus()});
$('#repeat').addEventListener('change',()=>{const v=Number($('#repeat').value);if(!Number.isInteger(v)||v<1||v>1000){toast(tr('Повторы: от 1 до 1000'));render();return}call('repeat',v)});
$('#step-list').addEventListener('dblclick',e=>{if(S.recording||S.playing)return;const row=e.target.closest('[data-row]');if(!row)return;const n=Number(row.dataset.row);selection=[n];anchor=n;call('selectSteps',String(n));render();delayModal()});
languageSelect.addEventListener('change',()=>{
 const next=languageSelect.value==='en'?'en':'ru';
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){languageSelect.value=interfaceLanguage;return;}
 if(host){languageSelect.value=interfaceLanguage;call('setLanguage',next);}
 else{applyInterfaceLanguage(next);render();}
});
if(host){window.chrome.webview.addEventListener('message',e=>{const d=e.data;if(!d)return;if(d.type==='state'){const old=S.selected;S=d;applyInterfaceLanguage(S.language);if(old!==S.selected||JSON.stringify(selection)!==JSON.stringify(S.rows)){selection=S.rows.slice();anchor=selection.length?selection[selection.length-1]:0}render()}else if(d.type==='progress'){operationProgress=d;renderProgress();}else if(d.type==='toast')toast(d.text,d.level||'info');else if(d.type==='updateCheck'){if(d.status==='available')openModal(tr('Доступно обновление'),loc`<p>Текущая версия: <strong>${esc(d.installed)}</strong></p><p>Новая версия: <strong>${esc(d.version)}</strong></p><p>После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова. Пользовательские макросы и изображения сохранятся.</p>`,()=>{call('applyUpdate');closeModal()},{okText:tr('Установить обновление')});else if(d.status==='latest')openModal(tr('Обновлений нет'),loc`<p>Установлена актуальная версия <strong>${esc(d.installed)}</strong>.</p>`,null,{noOK:true});else openModal(tr('Не удалось проверить обновления'),loc`<p>${esc(d.message||tr('Проверь подключение к интернету и попробуй ещё раз.'))}</p>`,null,{noOK:true});}else if(d.type==='closeModal')closeModal();else if(d.type==='openHotkeyPicker'){
 const mode=String(d.mode||'');
 if(!['new','copy','rekey'].includes(mode))return;
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){
  toast(tr('Сначала заверши текущую операцию и закрой открытое окно.'));
  return;
 }
 keyModal(mode);
}else if(d.type==='capturedHotkey'){if(keyPickerActive&&window.__applyCapturedMouseKey)window.__applyCapturedMouseKey(d.key)}else if(d.type==='imagePicked'){previewPath=d.path;previewData=d.preview;if($('#img-path'))$('#img-path').value=previewPath;if($('#image-preview'))$('#image-preview').innerHTML=previewData?loc`<img src="${esc(previewData)}" alt="Образец">`:tr('<span class="fallback">Изображение выбрано</span>')}});call('ready')}
render();
