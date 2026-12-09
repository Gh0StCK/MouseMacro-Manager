'use strict';
// Localization: only authored UI strings are translated. Interpolated user
// values are passed through untouched, including macro names and image paths.
// BEGIN UI TRANSLATIONS
let interfaceLanguage = 'ru';
const EN = {
  "Файл": "File",
  "Настройки…": "Settings…",
  "Настройки": "Settings",
  "Запускать свёрнутым в трей": "Start minimized to tray",
  "Уведомлять об активации профиля": "Notify when an application profile activates",
  "При включении этой настройки окно будет скрыто в трее при следующем запуске.": "When enabled, the window will be hidden in the system tray on the next launch.",
  "Макрос": "Macro",
  "Справка": "Help",
  "Выход": "Exit",
  "Переименовать": "Rename",
  "Сменить клавишу": "Change hotkey",
  "Копировать": "Copy",
  "Удалить": "Delete",
  "Добавить клики": "Add clicks",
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
  "Макросов пока нет — Ctrl+Alt+R для записи": "No macros — Ctrl+Alt+R to record",
  "Макросов пока нет": "No macros yet",
  "Добавить": "Add",
  "Шаги макроса:": "Macro steps:",
  "Выделить все": "Select all",
  "Действие": "Action",
  "Пауза перед": "Delay before",
  "Выберите макрос слева": "Select a macro on the left",
  "Дублировать выбранные шаги (Ctrl+D)": "Duplicate selected steps (Ctrl+D)",
  "Дублировать": "Duplicate",
  "Вверх": "Up",
  "Вниз": "Down",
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
  "Сменить горячую клавишу": "Change hotkey",
  "Нажми клавишу, сочетание или боковую кнопку мыши:": "Press a key, key combination or mouse side button:",
  "Нажми клавиши или боковую кнопку": "Press keys or a mouse side button",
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
  "Координаты, действие мыши и пауза перед шагом.": "Coordinates, mouse action and delay before the step.",
  "Координаты должны быть целыми числами, пауза — неотрицательной.": "Coordinates must be integers and delay must be non-negative.",
  "Координаты: -100000…100000; пауза: 0…600000 мс.": "Coordinates: -100000…100000; delay: 0…600000 ms.",
  "Левая": "Left",
  "Правая": "Right",
  "Средняя": "Middle",
  "Пауза перед шагом:": "Delay before step:",
  "Все числовые поля должны быть заполнены целыми числами": "All numeric fields must contain integers",
  "Проверь числовые значения": "Check the numeric values",
  "Сначала заверши текущую запись или воспроизведение.": "Finish recording or playback first.",
  "Версия: ": "Version: ",
  "Локальная программа на AutoHotkey v2 + WebView2.": "Local application built with AutoHotkey v2 and WebView2.",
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
  "Установить обновление": "Install update",
  "Обновлений нет": "No updates available",
  "Установлена актуальная версия ": "You have the latest version ",
  "Не удалось проверить обновления": "Could not check for updates",
  "Проверь подключение к интернету и попробуй ещё раз.": "Check your Internet connection and try again.",
  "Сначала заверши текущую операцию и закрой открытое окно.": "Finish the current operation and close the open dialog first.",
  "Язык интерфейса": "Interface language",
  "Выделено: ": "Selected: ",
  "Расчётное время: ": "Estimated time: ",
  "Неизвестно — устаревшие шаги": "Unknown — obsolete steps",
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
  "Устаревший шаг: удали его.": "Obsolete step: remove it.",
  "Сохранить запись (Ctrl+Alt+R)": "Save recording (Ctrl+Alt+R)",
  "Отменить запись (Ctrl+Alt+Esc)": "Cancel recording (Ctrl+Alt+Esc)",
  "Остановить воспроизведение (F9)": "Stop playback (F9)",
  "Изменить название макроса": "Change macro name",
  "Назначить горячую клавишу": "Assign hotkey",
  "Удалить макрос целиком": "Delete entire macro",
  "Добавить записанные клики после выделенного шага или в конец": "Record clicks after selected step or at end",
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
  "Достигнут предел 1 000 макросов.": "The 1,000-macro limit has been reached.",
  "Профиль:": "Profile:",
  "Профили…": "Profiles…",
  "Общие макросы": "Common macros",
  "Общий": "Common",
  "Приостановить макросы": "Pause macros",
  "Возобновить макросы": "Resume macros",
  "Горячие клавиши неактивны": "Hotkeys inactive",
  "Рабочий профиль: ": "Runtime profile: ",
  "Макросы приостановлены": "Macros paused",
  "Отключён": "Disabled",
  "Общий макрос — изменения для всех приложений": "Common macro — changes apply to all applications",
  "Копировать в профиль…": "Copy to profile…",
  "Переместить в профиль…": "Move to profile…",
  "Отключить макрос": "Disable macro",
  "Включить макрос": "Enable macro",
  "Профиль или макрос отключён.": "Profile or macro is disabled.",
  "Создай другой профиль.": "Create another profile.",
  "Управление профилями": "Manage profiles",
  "Новый профиль": "New profile",
  "Редактировать профиль": "Edit profile",
  "Дублировать профиль": "Duplicate profile",
  "Удалить профиль": "Delete profile",
  "Включить профиль": "Enable profile",
  "Отключить профиль": "Disable profile",
  "Полный путь к EXE:": "Full EXE path:",
  "Выбрать EXE…": "Browse EXE…",
  "Из открытых программ:": "From open applications:",
  "Выбери приложение": "Select application",
  "Путь к приложению обязателен.": "Application path is required.",
  "Целевой профиль:": "Destination profile:",
  "Продолжить": "Continue",
  "Клавиша уже занята в этом профиле.": "This hotkey is already assigned in this profile.",
  "Удаление профиля": "Delete profile",
  "Перенести макросы в общий профиль": "Move macros to Common",
  "Удалить профиль вместе с макросами": "Delete profile and its macros",
  "При конфликте перенос будет отменён полностью.": "If a conflict occurs, the entire move is canceled.",
  "Одиночная буква перехватывается в пределах активного профиля.": "A single-letter hotkey is intercepted within the active profile.",
  "Записываются только действия в одном окне выбранного приложения.": "Only actions in one window of the selected application are recorded.",
  "Все приложения": "All applications",
  "Макросов: ": "Macros: ",
  "Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; F9 и Ctrl+Alt+R/Esc зарезервированы.": "Supported: F1–F24, letters, digits, numpad, navigation keys, XButton1/XButton2 and middle mouse button, including Ctrl/Alt/Shift combinations. Win and system shortcuts are prohibited; F9 and Ctrl+Alt+R/Esc are reserved.",
  "(копия)": "(copy)",
  "Выбор": "Selection",
  "Создать копию": "Duplicate macro",
  "Выделить макрос": "Select macro",
  "Выбрано макросов: ": "Selected macros: ",
  "Выбери макросы слева": "Select macros on the left",
  "Действия над выбранными макросами находятся под списком. Чтобы редактировать шаги, выбери один макрос.": "Actions for the selected macros are below the list. Select one macro to edit its steps.",
  "Выбери один макрос.": "Select one macro.",
  "Нет макросов для выделения.": "No macros to select.",
  "Нет общего целевого профиля для выбранных макросов.": "No common destination profile for the selected macros.",
  "Выбранные макросы": "Selected macros",
  "Конфликт клавиши: ": "Hotkey conflict: ",
  "Назначь другую клавишу для этого макроса.": "Assign a different hotkey to this macro.",
  "Включить выбранные": "Enable selected",
  "Отключить выбранные": "Disable selected",
  "Удалить выбранные макросы?": "Delete selected macros?",
  "Будет удалено макросов: ": "Macros to delete: ",
  "Общие макросы удаляются для всех приложений.": "Common macros are removed for all applications.",
  "Профиль: ": "Profile: ",
  "Выделить все отображаемые макросы (Ctrl+A)": "Select all visible macros (Ctrl+A)",
  "Снять выделение с макросов": "Clear macro selection",
  "Нет выбранных макросов": "No macros selected",
  "Копии превысят предел 1 000 макросов.": "Copies would exceed the 1,000-macro limit.",
  "Конфликт с другим выбранным макросом.": "Conflicts with another selected macro.",
  "Шаги макроса": "Macro steps",
  "Включает общие макросы при работе в этом приложении и показывает их в редакторе; общий макрос имеет приоритет при конфликте": "Includes Common macros in this application and displays them in the editor; Common wins conflicts",
  "Оставить один": "Select one",
  "Общий макрос имеет приоритет.": "Common macro has priority.",
  "Приоритет общего": "Common priority",
  "Операция:": "Operation:",
  "Переместить": "Move",
  "В редакторе клавиши отключены": "Hotkeys disabled in editor",
  "Копирование и перенос макросов": "Copy or move macros",
  "Нет макросов в профиле": "No macros in profile",
  "Копия / перенос…": "Copy / move…",
  "Шаги": "Steps",
  "Редактировать…": "Edit…",
  "Редактировать выбранные шаги": "Edit selected steps",
  "Не учитывает системные задержки.": "Excludes system delays.",
  "Пользовательские макросы сохранятся.": "User macros will be preserved.",
  "Макросы не заменяются.": "Macros are not replaced.",
  "Редактирование:": "Editing:",
  "Профиль для редактирования; рабочий профиль определяется активным приложением": "Profile to edit; the foreground application determines the runtime profile",
  "Запусти нужную программу и выбери её из списка открытых программ. Для игр выбирай реальный игровой процесс, а не загрузчик.": "Start the application and select it from the running applications list. For games, select the actual game process, not its launcher.",
  "Выбери несколько шагов и нажми «Редактировать…», чтобы изменить их паузы.": "Select multiple steps and choose Edit… to change their delays."
};
const patternSpecials = String.fromCharCode(92)+'^$.*+?()[]{}|';
const englishPattern = new RegExp(Object.keys(EN).sort((a,b)=>b.length-a.length).map(key=>Array.from(key,c=>patternSpecials.includes(c)?String.fromCharCode(92)+c:c).join('')).join('|'),'g');
function tr(text){return interfaceLanguage==='en'?String(text).replace(englishPattern,key=>EN[key]):String(text);}
function loc(parts,...values){return parts.reduce((out,part,i)=>out+tr(part)+(i<values.length?String(values[i]):''),'');}
// END UI TRANSLATIONS

const $ = (s) => document.querySelector(s);
const languageSelect = document.getElementById('interface-language');
// Context menus and the classic menus use the same authored command lists.
for(const [source,target] of [['#menu-macro','#macro-context'],['#menu-service','#step-context']]){
 const menu=$(target);
 menu.innerHTML=$(source).innerHTML;
 menu.querySelectorAll('button').forEach(button=>button.setAttribute('role','menuitem'));
}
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
  closeMenus();
 }
 languageSelect.value=next;
}

let S = {macros:[],selected:0,steps:[],rows:[],recording:false,playing:false,status:'',version:'—'};
let selection = [], anchor = 0, modalAction = null, keyCaptureListener = null, keyMouseCaptureListener = null, keyMouseReleaseListener = null, keyWheelCaptureListener = null, keyPickerActive=false;
let macroSelection=[],macroAnchor=0,macroScope=null,nativePrimary=0,pendingPrimary=0;
let lastTableDataKey = null;
let timing = {ms:0,obsolete:false};
let activityState = null;
let modalReturnFocus = null;
let modalFocusTimer = null;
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
// Nominal schedule includes the click hold, but not OS delays.
function estimateTiming(steps,repeats){
 let target=0,elapsed=0,obsolete=false;
 for(const step of steps){
  target+=Number(step.delay)||0;
  elapsed=Math.max(elapsed,target);
  if(step.type==='image_click'||step.type==='wait_image')obsolete=true;
  else if(step.type!=='wheel')elapsed+=50;
 }
 return {ms:steps.length?elapsed*repeats+50:0,obsolete};
}
function formatDuration(ms){
 const locale=interfaceLanguage==='en'?'en-US':'ru-RU',en=interfaceLanguage==='en';
 const sec=Math.round(ms/100)/10;
 if(sec<60)return sec.toLocaleString(locale,{maximumFractionDigits:1})+(en?' s':' с');
 const rounded=Math.round(sec),h=Math.floor(rounded/3600),m=Math.floor(rounded%3600/60),s=rounded%60;
 return [h?h+(en?' h':' ч'):'',m?m+(en?' min':' мин'):'',s?s+(en?' s':' с'):''].filter(Boolean).join(' ');
}
const actionHints={
 transferProfile:'Копирование и перенос макросов',
 selectMacros:'Выделить все отображаемые макросы (Ctrl+A)',
 manageProfiles:'Управление профилями',pauseMacros:'Приостановить макросы',toggleMacro:'Отключить макрос',
 stop:'Остановить воспроизведение (F9)',
 rename:'Изменить название макроса',rekey:'Назначить горячую клавишу',
 deleteMacro:'Удалить макрос целиком',addClicks:'Добавить записанные клики после выделенного шага или в конец',
 duplicateStep:'Дублировать выбранные шаги (Ctrl+D)',
 selectAll:'Выделить все шаги макроса; Esc — снять выделение',editStep:'Редактировать выбранные шаги',deleteStep:'Удалить выделенные шаги',
 undoStep:'Отменить последнее изменение шагов (Ctrl+Z)',moveUp:'Переместить выбранный шаг вверх',
 moveDown:'Переместить выбранный шаг вниз',help:'Справка по управлению',about:'Версия и сведения о программе',
 settings:'Настройки',checkUpdate:'Проверить наличие новой версии',exit:'Закрыть программу'
};
function commandContext(shown=visibleMacros(),chosen=chosenMacros(shown)){
 return {shown,chosen,number:chosen.length,canCopy:S.macros.length+chosen.length<=1000,
  moveTargets:transferTargets(chosen,true),busy:S.recording||S.playing,count:S.steps.length,n:selection.length};
}
function unavailableReason(action,macro=selectedMacro(),context=commandContext()){
 const {busy,count,n,number,shown,canCopy,moveTargets}=context;
 if(action==='stop')return S.playing?'':'Нет активного воспроизведения.';
 if(['help','about','exit'].includes(action))return '';
 if(busy)return 'Сначала заверши запись или воспроизведение.';
 if(['checkUpdate','manageProfiles','pauseMacros','settings'].includes(action))return '';
 if(action==='selectMacros')return shown.length?'':'Нет макросов для выделения.';
 if(!number)return 'Выбери макрос.';
 if(action==='transferProfile')return canCopy||moveTargets.length?'':'Копии превысят предел 1 000 макросов.';
 if(['deleteMacro','toggleMacro'].includes(action))return '';
 if(number!==1||pendingPrimary)return 'Выбери один макрос.';
 if(action==='undoStep')return S.canUndo?'':'Нет изменений для отмены.';
 if(!macro)return 'Выбери макрос.';
 if(action==='selectAll'&&!count)return 'Нет шагов для выделения.';
 if(action==='addClicks'){
  if(n>1)return 'Для вставки выбери один шаг или сними выделение.';
  if(count>=10000)return 'Достигнут предел 10 000 шагов.';
 }
 if(['duplicateStep','editStep','deleteStep'].includes(action)&&!n)return 'Выбери один или несколько шагов.';
 if(action==='duplicateStep'&&count+n>10000)return 'Копии превысят предел 10 000 шагов.';
 if(action==='deleteStep'&&n>=count)return 'Нельзя удалить все шаги: удали макрос целиком';
 if(['moveUp','moveDown'].includes(action)&&n!==1)return 'Выбери ровно один шаг.';
 if(action==='moveUp'&&selection[0]===1)return 'Шаг уже первый.';
 if(action==='moveDown'&&selection[0]===count)return 'Шаг уже последний.';
 if(action==='editStep'&&S.steps.some(s=>selection.includes(s.n)&&['image_click','wait_image'].includes(s.type)))return 'Устаревший шаг: удали его.';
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

function profileList(){return S.profiles||[{id:1,name:'',exePath:'',enabled:true}]}
function profileById(id){return profileList().find(p=>p.id===Number(id))}
function profileName(id){return Number(id)===1?tr('Общий'):(profileById(id)?.name||'—')}
function currentProfile(){return S.selectedProfile||1}
function macroProfile(m){return m.profileId||1}
function canonicalKey(key){const k=String(key||'').toLowerCase();return ['^','!','+'].filter(x=>k.includes(x)).join('')+k.replace(/[\^!+]/g,'')}
function macroEnabled(m){return m.enabled!==false&&profileById(macroProfile(m))?.enabled!==false}
function visibleMacros(){
 const own=S.macros.filter(m=>macroProfile(m)===currentProfile());
 return currentProfile()!==1&&S.showCommon!==false?own.concat(S.macros.filter(m=>macroProfile(m)===1)):own;
}
function selectionScope(){return currentProfile()+'|'+(S.showCommon!==false)}
function syncMacroSelection(visible=visibleMacros()){
 const ids=new Set(visible.map(m=>m.id)),scope=selectionScope();
 const fallback=ids.has(S.selected)?S.selected:visible[0]?.id||0;
 if(scope!==macroScope){macroScope=scope;nativePrimary=S.selected;pendingPrimary=0;macroSelection=fallback?[fallback]:[];macroAnchor=fallback;}
 else {
  macroSelection=macroSelection.filter(id=>ids.has(id));
  if(pendingPrimary){
   if(S.selected===pendingPrimary){nativePrimary=S.selected;pendingPrimary=0}
   else if(ids.has(pendingPrimary))return;
   else pendingPrimary=0;
  }
  if(nativePrimary!==S.selected){nativePrimary=S.selected;macroSelection=fallback?[fallback]:[];macroAnchor=fallback;}
 }
 if(!macroSelection.length&&fallback){macroSelection=[fallback];macroAnchor=fallback}
 // Native state normally already has a visible selection. Handle empty or stale
 // snapshots without leaving a nonempty list with no editor selection.
 if(fallback&&!ids.has(S.selected)&&!pendingPrimary){
  if(host){pendingPrimary=fallback;call('selectMacro',fallback)}
  else{S.selected=fallback;nativePrimary=fallback}
 }
}
function chosenMacros(visible=visibleMacros()){
 const ids=new Set(macroSelection);
 return visible.filter(m=>ids.has(m.id));
}
function changeMacroSelection(ids,preferred=0){
 if(S.recording||S.playing)return;
 const allowed=new Set(visibleMacros().map(m=>m.id));
 macroSelection=[...new Set(ids)].filter(id=>allowed.has(id));
 if(!macroSelection.length&&allowed.size){
  macroSelection=[allowed.has(S.selected)?S.selected:allowed.values().next().value];
  macroAnchor=macroSelection[0];
 }
 if(macroSelection.length){
  const primary=macroSelection.includes(preferred)?preferred:macroSelection.includes(S.selected)?S.selected:macroSelection[0];
  if(primary!==S.selected||(pendingPrimary&&pendingPrimary!==primary)){
   selection=[];anchor=0;pendingPrimary=primary;
   if(host)call('selectMacro',primary);
   else{S.selected=primary;nativePrimary=primary;pendingPrimary=0}
  }
 }
 render();
}
// Share row selection semantics, but keep the nonempty macro-list rule.
function nextRowSelection(ids,selected,last,id,toggle=false,range=false){
 if(!ids.includes(id))return {ids:selected,anchor:last};
 if(range&&ids.includes(last)){
  const a=ids.indexOf(last),b=ids.indexOf(id),part=ids.slice(Math.min(a,b),Math.max(a,b)+1);
  return {ids:toggle?[...new Set([...selected,...part])]:part,anchor:last};
 }
 return {ids:toggle?(selected.includes(id)?selected.filter(x=>x!==id):[...selected,id]):[id],anchor:id};
}
function chooseMacro(id,toggle=false,range=false){
 const result=nextRowSelection(visibleMacros().map(m=>m.id),macroSelection,macroAnchor,id,toggle,range);
 macroAnchor=result.anchor;changeMacroSelection(result.ids,id);
}
function changeStepSelection(ids,preferred=0){
 if(S.recording||S.playing||pendingPrimary||chosenMacros().length!==1)return;
 const requested=new Set(ids);
 selection=S.steps.map(s=>s.n).filter(n=>requested.has(n));
 anchor=preferred||selection[0]||0;
 call('selectSteps',selection.join(','));render();
}
function chooseStep(id,toggle=false,range=false){
 const result=nextRowSelection(S.steps.map(s=>s.n),selection,anchor,id,toggle,range);
 changeStepSelection(result.ids,result.anchor);
}
function transferTargets(macros=chosenMacros(),move=false){
 if(!move)return profileList();
 const owners=new Set(macros.map(m=>macroProfile(m)));
 return profileList().filter(p=>!owners.has(p.id));
}
function buildTransferPlan(macros,target){
 const reserved=new Set(S.macros.filter(m=>macroProfile(m)===target).map(m=>canonicalKey(m.key)));
 const entries=macros.map(m=>({id:m.id,name:m.name,key:m.key,conflict:false}));
 for(const entry of entries){
  const key=canonicalKey(entry.key);
  if(!key||reserved.has(key)){entry.conflict=true}
  else reserved.add(key);
 }
 return {entries,reserved};
}
function scopedKeys(){
 return new Set(currentProfile()!==1&&S.showCommon!==false?S.macros.filter(m=>macroProfile(m)===1&&macroEnabled(m)).map(m=>canonicalKey(m.key)):[]);
}
function macroShadowed(m,keys){return macroProfile(m)!==1&&macroEnabled(m)&&keys.has(canonicalKey(m.key))}
function macroOrigin(m,keys){
 return !macroEnabled(m)?tr('Отключён'):macroShadowed(m,keys)?tr('Приоритет общего'):'';
}
function profileOptionMarkup(profiles){return profiles.map(p=>'<option value="'+p.id+'">'+esc((p.id===1?tr('Общий'):p.name)+(p.enabled===false?' — '+tr('Отключён'):''))+'</option>').join('')}
function profileOptions(exclude=0){return profileOptionMarkup(profileList().filter(p=>p.id!==exclude))}
function renderProfiles(){
 const picker=$('#profile-select'),options=profileOptions();
 if(picker.innerHTML!==options)picker.innerHTML=options;
 picker.value=String(currentProfile());
 const busy=!!(S.recording||S.playing);
 picker.disabled=busy;
 $('#shared-toggle').hidden=currentProfile()===1;
 $('#show-common').checked=S.showCommon!==false;
 $('#show-common').disabled=busy||currentProfile()===1;
 const pause=$('[data-action="pauseMacros"]');
 pause.textContent=tr(S.paused?'Возобновить макросы':'Приостановить макросы');
 pause.classList.toggle('paused',!!S.paused);
 $('#active-profile').textContent=S.paused?tr('Макросы приостановлены'):S.editorActive?tr('В редакторе клавиши отключены'):S.activeProfile?tr('Рабочий профиль: ')+profileName(S.activeProfile):tr('Горячие клавиши неактивны');
 $('#active-profile').title=$('#active-profile').textContent;
 $('#active-profile').classList.toggle('paused',!!S.paused);
}
function profileConflict(key,profileId,skip=0){return S.macros.some(m=>m.id!==skip&&macroProfile(m)===Number(profileId)&&canonicalKey(m.key)===canonicalKey(key))}
function profileKeyHint(key,profileId,skip=0){
 if(!key)return '';
 if(profileConflict(key,profileId,skip))return tr('Клавиша уже занята в этом профиле.');
 if(Number(profileId)!==1&&(Number(profileId)===currentProfile()?S.showCommon!==false:profileById(profileId)?.includeCommon!==false)&&S.macros.some(m=>macroProfile(m)===1&&macroEnabled(m)&&canonicalKey(m.key)===canonicalKey(key)))return tr('Общий макрос имеет приоритет.');
 return '';
}
function setProfilePath(path,name=''){
 const field=$('#profile-path');
 if(!field)return;
 field.value=path;
 const nameField=$('#profile-name');
 if(nameField&&!nameField.value.trim())nameField.value=(name||path.split(/[\\/]/).pop()||'').replace(/\.exe$/i,'');
}
function profileForm(id=0,duplicate=0){
 const original=profileById(id),copy=profileById(duplicate);
 const label=id?'Редактировать профиль':duplicate?'Дублировать профиль':'Новый профиль';
 const name=original?.name||(copy?profileName(copy.id)+' '+tr('(копия)'):'');
 const body=fld(tr('Название:'),'profile-name',name)+
  '<div class="form-row"><label for="profile-path">'+tr('Полный путь к EXE:')+'</label><div class="fileline"><input id="profile-path" type="text" value="'+esc(original?.exePath||'')+'"><button id="profile-browse">'+tr('Выбрать EXE…')+'</button></div></div>'+
  '<div class="form-row"><label for="profile-running">'+tr('Из открытых программ:')+'</label><select id="profile-running"><option value="">'+tr('Выбери приложение')+'</option></select></div><p class="hint">'+tr('Запусти нужную программу и выбери её из списка открытых программ. Для игр выбирай реальный игровой процесс, а не загрузчик.')+'</p>';
 openModal(tr(label),body,()=>{
  const n=$('#profile-name').value.trim(),path=$('#profile-path').value.trim();
  if(!n)return toast(tr('Название не может быть пустым'));
  if(!path)return toast(tr('Путь к приложению обязателен.'));
  call('profileSave',id,n,path,duplicate);
 },{wide:true});
 $('#profile-browse').onclick=()=>call('browseProfileExe');
 $('#profile-running').onchange=()=>{
  const selected=$('#profile-running'),option=selected.options[selected.selectedIndex];
  if(selected.value)setProfilePath(selected.value,option?.dataset.name||'');
 };
 call('listApps');
}
function fillProfileApplications(items){
 const select=$('#profile-running');
 if(!select)return;
 select.innerHTML='<option value="">'+tr('Выбери приложение')+'</option>'+items.map(x=>'<option value="'+esc(x.path)+'" data-name="'+esc(x.name)+'">'+esc(x.name+' — '+x.title)+'</option>').join('');
}
function deleteProfileModal(id){
 const count=S.macros.filter(m=>macroProfile(m)===id).length;
 openModal(tr('Удаление профиля'),'<p><strong>'+esc(profileName(id))+'</strong> · '+tr('Макросов: ')+count+'</p><div class="form-row"><label><input type="radio" name="profile-delete" value="move" checked> '+tr('Перенести макросы в общий профиль')+'</label><label><input type="radio" name="profile-delete" value="delete"> '+tr('Удалить профиль вместе с макросами')+'</label></div><div class="hint">'+tr('При конфликте перенос будет отменён полностью.')+'</div>',()=>{
  const mode=$('input[name="profile-delete"]:checked')?.value;
  if(mode)call('profileDelete',id,mode);
 },{okText:tr('Удалить'),wide:true});
}
function manageProfilesModal(){
 openModal(tr('Управление профилями'),'<div class="form-row"><label for="manage-profile">'+tr('Профиль:')+'</label><select id="manage-profile">'+profileOptions()+'</select></div><p id="managed-profile-info" class="hint"></p><div class="profile-actions"><button id="profile-new">'+tr('Новый профиль')+'</button><button id="profile-edit">'+tr('Редактировать профиль')+'</button><button id="profile-duplicate">'+tr('Дублировать профиль')+'</button><button id="profile-toggle"></button><button id="profile-delete" class="danger">'+tr('Удалить профиль')+'</button></div>',null,{wide:true,noOK:true,cancelText:tr('Закрыть')});
 const select=$('#manage-profile'),id=()=>Number(select.value);
 const update=()=>{
  const profile=profileById(id());
  $('#managed-profile-info').textContent=(id()===1?tr('Все приложения'):profile?.exePath||'')+' · '+tr('Макросов: ')+S.macros.filter(m=>macroProfile(m)===id()).length;
  $('#profile-edit').disabled=id()===1;
  $('#profile-delete').disabled=id()===1;
  $('#profile-toggle').textContent=tr(profile?.enabled===false?'Включить профиль':'Отключить профиль');
 };
 select.value=String(currentProfile());select.onchange=update;update();
 $('#profile-new').onclick=()=>profileForm();
 $('#profile-edit').onclick=()=>profileForm(id());
 $('#profile-duplicate').onclick=()=>profileForm(0,id());
 $('#profile-toggle').onclick=()=>call('profileToggle',id());
 $('#profile-delete').onclick=()=>deleteProfileModal(id());
}
function transferModal(){
 const macros=chosenMacros(),context=commandContext(undefined,macros);
 if(!macros.length)return;
 const {canCopy,moveTargets}=context;
 const modes=(canCopy?'<option value="copy">'+tr('Копировать')+'</option>':'')+(moveTargets.length?'<option value="move">'+tr('Переместить')+'</option>':'');
 if(!modes)return;
 openModal(tr('Копирование и перенос макросов'),'<p>'+tr('Выбрано макросов: ')+macros.length+'</p><div class="form-row"><label for="transfer-mode">'+tr('Операция:')+'</label><select id="transfer-mode">'+modes+'</select></div><div class="form-row"><label for="transfer-profile">'+tr('Целевой профиль:')+'</label><select id="transfer-profile"></select></div>',()=>{
  const moving=$('#transfer-mode').value==='move',target=Number($('#transfer-profile').value);
  if(!moving&&S.macros.length+macros.length>1000)return toast(tr('Копии превысят предел 1 000 макросов.'));
  if(!transferTargets(macros,moving).some(p=>p.id===target))return;
  const plan=buildTransferPlan(macros,target),conflicts=plan.entries.filter(x=>x.conflict);
  const submit=()=>call('transferBatch',plan.entries.map(x=>x.id+':'+x.key).join(','),target,moving?'move':'copy');
  if(!conflicts.length)return submit();
  closeModal();
  function resolveNext(index){
   if(index===conflicts.length)return submit();
   const entry=conflicts[index];
   keyModal('transfer',{macroId:entry.id,profileId:target,move:moving,key:entry.key,name:entry.name,taken:plan.reserved,progress:(index+1)+'/'+conflicts.length,onConfirm:key=>{
    entry.key=key;plan.reserved.add(canonicalKey(key));resolveNext(index+1);
   }});
  }
  resolveNext(0);
 },{okText:tr('Продолжить')});
 const mode=$('#transfer-mode'),target=$('#transfer-profile');
 const updateTargets=()=>{
  const choices=transferTargets(macros,mode.value==='move'),previous=Number(target.value);
  target.innerHTML=profileOptionMarkup(choices);
  if(choices.some(p=>p.id===previous))target.value=String(previous);
  else if(choices.some(p=>p.id===currentProfile()))target.value=String(currentProfile());
  else if(choices.length)target.value=String(choices[0].id);
 };
 mode.onchange=updateTargets;updateTargets();
}

function render(){
 const shown=visibleMacros();
 syncMacroSelection(shown);
 $('#macro-count').textContent=shown.length;
 renderProfiles();
 const tableKey=S.dataKey==null?null:S.dataKey+'|'+interfaceLanguage+'|'+currentProfile()+'|'+(S.showCommon!==false);
 if(tableKey===null||tableKey!==lastTableDataKey){
  const keys=scopedKeys();
  let lastOwner=0;
  const macroMarkup=shown.length?shown.map(m=>{
   const owner=macroProfile(m),origin=macroOrigin(m,keys),inactive=!macroEnabled(m)||macroShadowed(m,keys);
   const heading=currentProfile()!==1&&S.showCommon!==false&&lastOwner!==owner?'<tr class="macro-section"><td colspan="3">'+esc(owner===1?tr('Общие макросы'):profileName(owner))+'</td></tr>':'';
   lastOwner=owner;
   return heading+'<tr data-id="'+m.id+'" tabindex="0" aria-selected="false" class="'+(inactive?'inactive-macro':'')+'"><td title="'+esc(m.name+(origin?' — '+origin:''))+'"><span class="macro-name">'+esc(m.name)+'</span>'+(origin?'<span class="macro-origin">'+esc(origin)+'</span>':'')+'</td><td title="'+esc(displayKey(m.key))+'">'+esc(displayKey(m.key))+'</td><td>'+m.count+'</td></tr>';
  }).join(''):tr('<tr class="placeholder"><td colspan="3">Макросов пока нет — Ctrl+Alt+R для записи</td></tr>');
  if(macroMarkup!==lastMacroMarkup){$('#macro-list').innerHTML=macroMarkup;lastMacroMarkup=macroMarkup;}
  // Refresh row markup only when step contents change, not when selection changes.
  // Replacing <tr> after the first click prevents a normal browser dblclick.
  const stepMarkup=S.steps.length?S.steps.map(s=>loc`<tr data-row="${s.n}" tabindex="0"><td>${s.n}</td><td title="${esc(s.detail)}">${esc(s.detail)}</td><td>${s.delay} мс</td></tr>`).join(''):'<tr class="placeholder"><td colspan="3">'+(selectedMacro()?tr('Шагов пока нет'):tr('Выбери макрос слева'))+'</td></tr>';
  if(stepMarkup!==lastStepMarkup){$('#step-list').innerHTML=stepMarkup;lastStepMarkup=stepMarkup;}
  timing=estimateTiming(S.steps,selectedMacro()?.repeat||1);
  lastTableDataKey=tableKey;
 }
 const macroIds=new Set(macroSelection);
 $('#macro-list').querySelectorAll('tr[data-id]').forEach(row=>{
  const selected=macroIds.has(Number(row.dataset.id));
  row.classList.toggle('selected',selected);row.setAttribute('aria-selected',String(selected));

 });
 const group=chosenMacros(shown),context=commandContext(shown,group),single=group.length===1&&!pendingPrimary&&group[0].id===S.selected;
 $('#single-editor').hidden=!single;
 $('#group-editor').hidden=single;
 $('#group-title').textContent=group.length?tr('Выбрано макросов: ')+group.length:tr('Нет выбранных макросов');
 $('#group-description').textContent=group.length?tr('Действия над выбранными макросами находятся под списком. Чтобы редактировать шаги, выбери один макрос.'):tr('Нет макросов в профиле');
 const summary=(group.length>1?group:[]).map(m=>'<div class="group-item"><span>'+esc(m.name)+'</span><span>'+esc(profileName(macroProfile(m)))+'</span><span>'+esc(displayKey(m.key))+'</span></div>').join('');
 if($('#group-list').innerHTML!==summary)$('#group-list').innerHTML=summary;
 const detail=single?group[0]:null;
 $('#macro-detail-name').textContent=detail?.name||'';
 $('#macro-detail-name').title=detail?.name||'';
 $('#macro-detail-key').textContent=detail?displayKey(detail.key):'';
 $('#macro-detail-profile').textContent=detail?tr('Профиль: ')+profileName(macroProfile(detail)):'';
 $('#macro-detail-profile').title=$('#macro-detail-profile').textContent;

 const selectedRows=new Set(selection);
 $('#step-list').querySelectorAll('tr[data-row]').forEach(row=>row.classList.toggle('selected',selectedRows.has(Number(row.dataset.row))));
 const macro=selectedMacro(),busy=S.recording||S.playing;
 languageSelect.disabled=!!busy;
 $('#step-title').textContent=tr('Шаги макроса');
 $('#step-title').title=macro?macro.name:tr('Шаги макроса');
 const owner=$('#macro-owner');owner.hidden=!(macro&&macroProfile(macro)===1&&currentProfile()!==1);owner.textContent=owner.hidden?'':tr('Общий макрос — изменения для всех приложений');
 $('#step-counter').textContent=macro?tr('Шагов: ')+S.steps.length+(selection.length?' · '+tr('Выделено: ')+selection.length:''):'';
 $('#duration').textContent=macro?tr('Расчётное время: ')+(timing.obsolete?tr('Неизвестно — устаревшие шаги'):'≈ '+formatDuration(timing.ms)):'';
 $('#duration').title=tr('Не учитывает системные задержки.');
 if(document.activeElement!==$('#repeat')) $('#repeat').value=macro?macro.repeat:1;
 $('#repeat').disabled=!single||busy;
 $('#repeat').title=tr(!macro?'Выбери макрос.':busy?'Сначала заверши запись или воспроизведение.':'Число повторов при запуске (1–1000)');
 $('#lamp').className='state-lamp'+(S.recording?' recording':S.playing?' playing':'');
 $('#status').textContent=S.status||tr('Готово — F9 для аварийной остановки');
 $('#status').title=$('#status').textContent;
 const reasons=new Map();
 document.querySelectorAll('[data-action]').forEach(b=>{
  const cmd=b.dataset.action;
  if(!reasons.has(cmd))reasons.set(cmd,unavailableReason(cmd,macro,context));
  const reason=reasons.get(cmd);
  b.disabled=!!reason;
  const allSelected=cmd==='selectAll'&&S.steps.length>0&&selection.length===S.steps.length;
  if(cmd==='selectAll')b.textContent=tr(allSelected?'Снять выделение':'Выделить все');
  if(cmd==='toggleMacro')b.textContent=tr(group.length>1?(group.some(m=>m.enabled===false)?'Включить выбранные':'Отключить выбранные'):(group[0]?.enabled===false?'Включить макрос':'Отключить макрос'));
  if(cmd==='selectMacros')b.textContent=tr(group.length>1&&group.length===shown.length?'Оставить один':'Выделить все');
  b.title=tr(reason||(allSelected?'Снять выделение со всех шагов (Esc)':actionHints[cmd])||'');
 });
 $('#side-status').textContent='v'+(S.version||'—')+' • '+(S.playing?tr('F9 — остановить воспроизведение'):S.recording?tr('Ctrl+Alt+R — сохранить • Ctrl+Alt+Esc — отменить'):tr('Ctrl+Alt+R — запись • F9 — стоп'));
 refreshActivity();
}
function closeMenus(){document.querySelectorAll('.menu-wrap.open').forEach(x=>x.classList.remove('open'));$('#macro-context').hidden=true;$('#step-context').hidden=true}
function showContext(menu,x,y){
 menu.hidden=false;
 const rect=menu.getBoundingClientRect();
 menu.style.left=Math.max(0,Math.min(x,window.innerWidth-rect.width-4))+'px';
 menu.style.top=Math.max(0,Math.min(y,window.innerHeight-rect.height-4))+'px';
}
function openMacroContext(id,x,y){
 if(S.recording||S.playing||$('#overlay').classList.contains('visible'))return;
 closeMenus();
 if(!macroSelection.includes(id))chooseMacro(id);
 showContext($('#macro-context'),x,y);
}
function openStepContext(n,x,y){
 if(S.recording||S.playing||$('#overlay').classList.contains('visible')||chosenMacros().length!==1||pendingPrimary)return;
 closeMenus();
 if(n&&!selection.includes(n)){
  changeStepSelection([n],n);
 }
 showContext($('#step-context'),x,y);
}
function openModal(title,html,onOK,opt={}){clearTimeout(modalFocusTimer);if(!$('#overlay').classList.contains('visible'))modalReturnFocus=document.activeElement;modalAction=onOK;$('#modal-title').textContent=title;$('#modal-content').innerHTML=html;$('#modal').classList.toggle('wide',!!opt.wide);$('#modal-ok').textContent=opt.okText||tr('Сохранить');$('#modal-ok').style.display=opt.noOK?'none':'';$('#modal-cancel').textContent=opt.cancelText||tr('Отмена');$('#overlay').classList.add('visible');if(host)call('modalState','on');modalFocusTimer=setTimeout(()=>{if($('#overlay').classList.contains('visible')&&!$('#modal-content').contains(document.activeElement))($('#modal-content').querySelector('input:not([type=hidden])')||$('#modal')).focus()},50)}
function closeModal(){clearTimeout(modalFocusTimer);modalFocusTimer=null;const wasOpen=$('#overlay').classList.contains('visible');if(keyCaptureListener){window.removeEventListener('keydown',keyCaptureListener,true);keyCaptureListener=null;}if(keyMouseCaptureListener){window.removeEventListener('mousedown',keyMouseCaptureListener,true);keyMouseCaptureListener=null;}if(keyMouseReleaseListener){window.removeEventListener('mouseup',keyMouseReleaseListener,true);window.removeEventListener('auxclick',keyMouseReleaseListener,true);keyMouseReleaseListener=null;}if(keyWheelCaptureListener){window.removeEventListener('wheel',keyWheelCaptureListener,true);keyWheelCaptureListener=null;}if(keyPickerActive){keyPickerActive=false;call('picker','off');}window.__applyCapturedMouseKey=null;modalAction=null;$('#overlay').classList.remove('visible');if(wasOpen&&host)call('modalState','off');if(wasOpen&&modalReturnFocus?.isConnected&&!modalReturnFocus.disabled)modalReturnFocus.focus();modalReturnFocus=null}
$('#close-modal').onclick=closeModal;$('#modal-cancel').onclick=closeModal;$('#modal-ok').onclick=e=>{if(e.detail<=1&&modalAction)modalAction()};
// Editor dialogs require explicit confirmation or cancellation. A drag from an input can produce a click on the overlay; never dismiss on the backdrop.
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'&&!e.ctrlKey&&!e.altKey&&!e.metaKey){
  const wasOpen=$('#overlay').classList.contains('visible')||!!$('.menu-wrap.open')||!$('#macro-context').hidden||!$('#step-context').hidden;
  closeMenus();closeModal();
  if(!wasOpen&&!e.target.closest('input,textarea,select,[contenteditable]')){
   if(e.target.closest('.leftpanel'))changeMacroSelection([]);
   else if(selection.length)changeStepSelection([]);
  }
 }else if(!$('#overlay').classList.contains('visible')&&!e.ctrlKey&&!e.altKey&&!e.metaKey&&(e.key==='Enter'||e.key===' ')){
  const row=e.target.closest('tr[data-row],tr[data-id]');if(row){e.preventDefault();row.click()}
 }
});
document.addEventListener('keydown',e=>{
 if($('#overlay').classList.contains('visible')||e.target.closest('input,textarea,select,[contenteditable]'))return;
 if(e.ctrlKey&&!e.altKey&&!e.shiftKey&&!e.metaKey&&e.key.toLowerCase()==='a'){
  if(e.target.closest('.leftpanel')){e.preventDefault();changeMacroSelection(visibleMacros().map(m=>m.id))}
  else if(e.target.closest('.rightpanel')&&chosenMacros().length===1&&!pendingPrimary&&!S.recording&&!S.playing){
   e.preventDefault();changeStepSelection(S.steps.map(s=>s.n));
  }
 }
 if(e.key==='ContextMenu'||(e.shiftKey&&e.key==='F10')){
  const row=e.target.closest('tr[data-id],tr[data-row]');
  if(row){e.preventDefault();const r=row.getBoundingClientRect();if(row.dataset.id)openMacroContext(Number(row.dataset.id),r.left+16,r.bottom);else openStepContext(Number(row.dataset.row),r.left+16,r.bottom);}
 }
});
// Keyboard shortcuts affect steps only outside modal/input fields.
document.addEventListener('keydown',e=>{
 if(!e.ctrlKey||e.shiftKey||e.altKey||e.metaKey||!['d','z'].includes(e.key.toLowerCase()))return;
 if($('#overlay').classList.contains('visible'))return;
 if(e.target.closest('input,textarea,select,[contenteditable],.leftpanel'))return;
 e.preventDefault();
 if(!e.repeat)action(e.key.toLowerCase()==='d'?'duplicateStep':'undoStep');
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
document.addEventListener('contextmenu',e=>{e.preventDefault();const row=e.target.closest('tr[data-id],tr[data-row]');if(row){if(row.dataset.id)openMacroContext(Number(row.dataset.id),e.clientX,e.clientY);else openStepContext(Number(row.dataset.row),e.clientX,e.clientY)}});
document.addEventListener('dragstart',e=>e.preventDefault());
document.addEventListener('dragover',e=>e.preventDefault());
document.addEventListener('drop',e=>e.preventDefault());
// Wheel scrolling must not edit a number or zoom the desktop interface.
// The hotkey picker captures modified wheel events on window first.
document.addEventListener('wheel',e=>{
 if(e.ctrlKey||e.metaKey||e.target.closest('input[type="number"]'))e.preventDefault();
},{passive:false});
document.addEventListener('keydown',e=>{
 if(!keyPickerActive&&e.repeat&&['Enter',' '].includes(e.key)&&e.target.closest('button'))e.preventDefault();
},true);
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
function keyModal(mode,transfer=null){
 keyPickerActive=true;call('picker','on');
 const cap=transfer?tr(transfer.move?'Переместить в профиль…':'Копировать в профиль…'):mode==='new'?tr('Горячая клавиша нового макроса'):tr('Сменить горячую клавишу');
 const profileId=transfer?transfer.profileId:mode==='new'?currentProfile():macroProfile(selectedMacro());
 const skip=transfer?(transfer.move?transfer.macroId:0):mode==='rekey'?selectedMacro().id:0;
 let current=transfer?transfer.key:mode==='rekey'?(selectedMacro()?.key||''):'';
 const extra=mode==='new'&&profileId!==1?tr('Записываются только действия в одном окне выбранного приложения.'):'';
 const keyHint=v=>transfer?.taken?.has(canonicalKey(v))?tr('Конфликт с другим выбранным макросом.'):profileKeyHint(v,profileId,skip);
 const conflictText=transfer?.name?'<p><strong>'+esc(transfer.name)+'</strong> · '+tr('Конфликт клавиши: ')+esc(transfer.progress||'')+'</p><p>'+tr('Назначь другую клавишу для этого макроса.')+'</p>':'';
 openModal(cap,conflictText+loc`<p>Профиль: <strong>${esc(profileName(profileId))}</strong></p><label>Нажми клавишу, сочетание или боковую кнопку мыши:</label><div class="key-preview" id="key-preview">${esc(current?displayKey(current):tr('Нажми клавиши или боковую кнопку'))}</div><div class="hint">Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; F9 и Ctrl+Alt+R/Esc зарезервированы. Одиночная буква перехватывается в пределах активного профиля. ${esc(extra)}</div><p id="profile-key-hint" class="hint">${esc(keyHint(current))}</p>`,()=>{
  if(!current)return toast(tr('Сначала нажми допустимую клавишу или кнопку.'));
  if(isProtectedKey(current))return toast(tr('Эта клавиша зарезервирована. Выбери другую.'));
  if(profileConflict(current,profileId,skip)||transfer?.taken?.has(canonicalKey(current)))return toast(keyHint(current)||tr('Клавиша уже занята в этом профиле.'));
  closeModal();
  if(transfer?.onConfirm)transfer.onConfirm(current);
  else if(mode==='new')call('startRecording',current,profileId);
  else call(mode,current);
 },{okText:tr('Подтвердить')});
 const setKey=v=>{if(!v||!$('#key-preview'))return;
  if(isProtectedKey(v))return toast(tr('Системная или служебная клавиша: выбери другую.'));
  current=v;$('#key-preview').textContent=displayKey(v);$('#profile-key-hint').textContent=keyHint(v);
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

function delayModal(){const selectedRows=new Set(selection);const selected=S.steps.filter(s=>selectedRows.has(s.n));if(!selected.length){toast(tr('Сначала выдели один или несколько шагов.'));return;}const same=selected.every(s=>s.delay===selected[0].delay);openModal(selected.length===1?tr('Изменить паузу'):tr('Массовое изменение пауз'),loc`<label for="delay-input">Пауза ПЕРЕД ${selected.length===1?tr('шагом №')+selected[0].n:selected.length+tr(' выбранными шагами')}</label><div class="inlineform"><input type="number" id="delay-input" min="0" max="600000" value="${same?selected[0].delay:''}" placeholder="мс"> мс</div><div class="inset">1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.</div>`,()=>{const raw=$('#delay-input').value.trim();if(!/^\d+$/.test(raw))return toast(tr('Введи задержку от 0 до 600000 мс'));const val=Number(raw);if(!Number.isInteger(val)||val>600000)return toast(tr('Нужна задержка от 0 до 600000 мс'));call('delay',val)},{okText:tr('Применить')})}
function clickModal(step){
 if(!step||!['click','wheel'].includes(step.type))return toast(tr('Выбери клик или прокрутку мыши.'));
 const buttons=[['LButton',tr('Левая кнопка')],['RButton',tr('Правая кнопка')],['MButton',tr('Средняя кнопка')],['WheelUp',tr('Колесо вверх')],['WheelDown',tr('Колесо вниз')]];
 openModal(tr('Редактирование шага №')+step.n,loc`<div class="form-row"><label for="edit-x">Координата X:</label><input id="edit-x" type="number" step="1" value="${step.x}"></div><div class="form-row"><label for="edit-y">Координата Y:</label><input id="edit-y" type="number" step="1" value="${step.y}"></div><div class="form-row"><label for="edit-button">Действие мыши:</label><select id="edit-button">${buttons.map(([v,label])=>loc`<option value="${v}" ${step.button===v?'selected':''}>${label}</option>`).join('')}</select></div><div class="form-row"><label for="edit-delay">Пауза ПЕРЕД шагом, мс:</label><input id="edit-delay" type="number" min="0" max="600000" step="1" value="${step.delay}"></div><div class="inset">Координаты, действие мыши и пауза перед шагом. Выбери несколько шагов и нажми «Редактировать…», чтобы изменить их паузы.</div>`,()=>{
   const x=$('#edit-x').value.trim(),y=$('#edit-y').value.trim(),d=$('#edit-delay').value.trim(),b=$('#edit-button').value;
   if(!/^-?\d+$/.test(x)||! /^-?\d+$/.test(y)||! /^\d+$/.test(d))return toast(tr('Координаты должны быть целыми числами, пауза — неотрицательной.'));
   if(![x,y].every(v=>Math.abs(Number(v))<=100000)||Number(d)>600000)return toast(tr('Координаты: -100000…100000; пауза: 0…600000 мс.'));
   call('editClick',step.n,x,y,b,d);
 },{okText:tr('Применить')});
}
function settingsModal(){
 openModal(tr('Настройки'),loc`<label class="setting-check"><input id="start-minimized" type="checkbox" ${S.startMinimized?'checked':''}> Запускать свёрнутым в трей</label><p class="hint">При включении этой настройки окно будет скрыто в трее при следующем запуске.</p><label class="setting-check"><input id="profile-notifications" type="checkbox" ${S.profileNotifications!==false?'checked':''}> Уведомлять об активации профиля</label>`,()=>call('setAppSettings',$('#start-minimized').checked?'1':'0',$('#profile-notifications').checked?'1':'0'));
}
function modalConfirm(title,text,fn){openModal(title,loc`<p style="line-height:1.5">${esc(text)}</p>`,()=>{fn();closeModal()},{okText:tr('Подтвердить')})}
function action(action,trigger=null){closeMenus();const busy=S.recording||S.playing;const m=selectedMacro();const reason=unavailableReason(action,m);if(reason)return toast(tr(reason),'warning');if(action==='stop')return call('stop');if(action==='help')return call('help');
 if(action==='settings')return settingsModal();
 if(action==='manageProfiles')return manageProfilesModal();
 if(action==='pauseMacros')return call('pauseMacros');
 if(action==='transferProfile')return transferModal();
 if(action==='selectMacros'){
  const ids=visibleMacros().map(m=>m.id);
  return changeMacroSelection(macroSelection.length>1&&macroSelection.length===ids.length?[S.selected]:ids);
 }
 if(action==='toggleMacro'){
  const items=chosenMacros();
  return call('batchMacro',items.map(m=>m.id).join(','),items.some(m=>m.enabled===false)?'enable':'disable');
 }
 if(action==='deleteMacro'){
  const items=chosenMacros(),ids=items.map(m=>m.id).join(',');
  const warning=items.some(m=>macroProfile(m)===1)?' '+tr('Общие макросы удаляются для всех приложений.'):'';
  return modalConfirm(tr('Удалить выбранные макросы?'),tr('Будет удалено макросов: ')+items.length+'.'+warning,()=>call('batchMacro',ids,'delete'));
 }
 if(action==='about')return openModal(tr('О программе'),loc`<p><strong>MouseMacro</strong></p><p>Версия: <strong>${esc(S.version||'—')}</strong></p><p>Локальная программа на AutoHotkey v2 + WebView2.</p><p>Обновления загружаются из репозитория Gh0StCK/MouseMacro-Manager на GitHub. Макросы не заменяются.</p>`,null,{noOK:true,cancelText:tr('Закрыть')});
 if(action==='checkUpdate'){if(busy)return toast(tr('Сначала заверши запись или воспроизведение.'));openModal(tr('Проверка обновлений'),tr('<p>Проверяю доступные версии на GitHub…</p>'),null,{noOK:true});return call('checkUpdate');}
 if(action==='exit')return modalConfirm(tr('Выход'),tr('Завершить программу? Во время записи лучше сначала сохранить её сочетанием Ctrl+Alt+R.'),()=>call('exit'));
 if(action==='undoStep'){if(busy)return toast(tr('Сначала закончи запись или воспроизведение.'));return call('undoStep');}
 if(!m)return toast(tr('Выбери макрос слева'));if(busy)return toast(tr('Сначала закончи запись или воспроизведение.'));
 if(action==='rename')return openModal(tr('Переименовать макрос'),fld(tr('Название:'),'name',m.name),()=>{let v=$('#name').value.trim();if(!v)return toast(tr('Название не может быть пустым'));call('rename',v);closeModal()});
 if(action==='rekey')return keyModal('rekey');
 if(action==='addClicks')return call('recordExtra');
 if(action==='editStep'){
  if(selection.length>1)return delayModal();
  const st=S.steps.find(s=>s.n===selection[0]);
  if(!st)return toast(tr('Шаг не найден.'));
  return clickModal(st);
 }
 if(action==='duplicateStep'){if(!selection.length)return toast(tr('Сначала выдели один или несколько шагов'));return call('duplicateStep');}
 if(action==='selectAll')return changeStepSelection(selection.length===S.steps.length?[]:S.steps.map(s=>s.n))
 if(action==='moveUp'||action==='moveDown'){if(selection.length!==1)return toast(tr('Для перемещения выбери один шаг'));return call(action)}
 if(action==='deleteStep'){if(!selection.length)return toast(tr('Сначала выдели шаги для удаления'));if(selection.length===S.steps.length)return toast(tr('Нельзя удалить все шаги: удали макрос целиком'));if(selection.length>1)return modalConfirm(tr('Удалить выбранные шаги?'),tr('Будут удалены ')+selection.length+tr(' шагов. Паузы удалённых шагов перейдут к следующим оставшимся шагам.'),()=>call('deleteStep'));return call('deleteStep')}
}
document.addEventListener('click',e=>{const menuBtn=e.target.closest('[data-menu]');if(menuBtn){const owner=menuBtn.closest('.menu-wrap');const was=owner.classList.contains('open');closeMenus();owner.classList.toggle('open',!was);return}const row=e.target.closest('tr[data-id]');if(row){closeMenus();chooseMacro(Number(row.dataset.id),e.ctrlKey,e.shiftKey);return}const step=e.target.closest('[data-row]');if(step){closeMenus();chooseStep(Number(step.dataset.row),e.ctrlKey,e.shiftKey);return}const actionBtn=e.target.closest('[data-action]');if(actionBtn&&!actionBtn.disabled){if(e.detail<=1||['moveUp','moveDown'].includes(actionBtn.dataset.action))action(actionBtn.dataset.action,actionBtn);return}if(!e.target.closest('.menu-wrap,#macro-context,#step-context'))closeMenus()});
$('#repeat').addEventListener('change',()=>{const v=Number($('#repeat').value);if(!Number.isInteger(v)||v<1||v>1000){toast(tr('Повторы: от 1 до 1000'),'warning');$('#repeat').value=selectedMacro()?.repeat||1;return}if(v!==selectedMacro()?.repeat)call('repeat',v)});
$('#step-list').addEventListener('dblclick',e=>{const row=e.target.closest('[data-row]');if(!row||S.recording||S.playing||pendingPrimary)return;const n=Number(row.dataset.row);changeStepSelection([n],n);action('editStep')});
$('#profile-select').addEventListener('change',()=>{const id=Number($('#profile-select').value);if(host)call('selectProfile',id);else{S.selectedProfile=id;render()}});
$('#show-common').addEventListener('change',()=>{const show=$('#show-common').checked;if(host)call('showCommon',show?'1':'0');else{S.showCommon=show;render()}});
languageSelect.addEventListener('change',()=>{
 const next=languageSelect.value==='en'?'en':'ru';
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){languageSelect.value=interfaceLanguage;return;}
 if(host){languageSelect.value=interfaceLanguage;call('setLanguage',next);}
 else{applyInterfaceLanguage(next);render();}
});
if(host){
 window.chrome.webview.addEventListener('message',e=>{
  const d=e.data;
  if(!d)return;
  if(d.type==='state'){
   const old=S.selected;
   S=d;
   applyInterfaceLanguage(S.language);
   if(old!==S.selected||JSON.stringify(selection)!==JSON.stringify(S.rows)){
    selection=S.rows.slice();
    anchor=selection.length?selection[selection.length-1]:0;
   }
   render();
  }
  else if(d.type==='activity'){activityState=d;refreshActivity()}
  else if(d.type==='toast')toast(d.text,d.kind||'info');
  else if(d.type==='trayCheckUpdate'){if(!$('#overlay').classList.contains('visible'))action('checkUpdate')}
  else if(d.type==='updateCheck'){
   if(d.status==='available')openModal(tr('Доступно обновление'),loc`<p>Текущая версия: <strong>${esc(d.installed)}</strong></p><p>Новая версия: <strong>${esc(d.version)}</strong></p><p>После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова. Пользовательские макросы сохранятся.</p>`,()=>{call('applyUpdate');closeModal()},{okText:tr('Установить обновление')});
   else if(d.status==='latest')openModal(tr('Обновлений нет'),loc`<p>Установлена актуальная версия <strong>${esc(d.installed)}</strong>.</p>`,null,{noOK:true});
   else openModal(tr('Не удалось проверить обновления'),loc`<p>${esc(d.message||tr('Проверь подключение к интернету и попробуй ещё раз.'))}</p>`,null,{noOK:true});}
  else if(d.type==='closeModal')closeModal();
  else if(d.type==='profileApplications')fillProfileApplications(d.items||[]);
  else if(d.type==='profileExe')setProfilePath(d.path);
  else if(d.type==='openHotkeyPicker'){
   const mode=String(d.mode||'');
   if(!['new','rekey'].includes(mode))return;
   if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){
    toast(tr('Сначала заверши текущую операцию и закрой открытое окно.'));
    return;
   }
   keyModal(mode);
  }
  else if(d.type==='capturedHotkey'){if(keyPickerActive&&window.__applyCapturedMouseKey)window.__applyCapturedMouseKey(d.key)}
 });
 call('ready');
}
render();
