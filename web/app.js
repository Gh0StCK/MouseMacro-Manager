'use strict';
// Localization: only authored UI strings are translated. Interpolated user
// values are passed through untouched, including macro names and image paths.
// BEGIN UI TRANSLATIONS
let interfaceLanguage = 'ru';
const EN = {
  "Вставить макрос": "Insert macro",
  "Составной макрос": "Composite macro",
  "Создать составной макрос": "Create composite macro",
  "Открыть вложенный макрос": "Open nested macro",
  "Поиск макроса": "Search macros",
  "Нет доступных макросов.": "No eligible macros.",
  "Выбери вложенный макрос.": "Select a nested macro.",
  "Без горячей клавиши": "No hotkey",
  "Повторы вызова:": "Call repetitions:",
  "Выбери один вложенный макрос.": "Select one nested macro.",
  "Вызов макроса": "Macro call",
  "Нет совпадений": "No matches",
  "Проверь значения.": "Check the values.",
  "Создать": "Create",
  "Вставить": "Insert",

  "Затрагиваемые макросы": "Affected macros",
  "Выбранные шаги": "Selected steps",
  "Раскрыть повторения": "Expand repeated steps",
  "Свернуть повторения": "Collapse repeated steps",
  "Показать отдельные шаги": "Show individual steps",
  "Объединить повторения и нажатия клавиш": "Group repetitions and key presses",
  "Пауза перед первым шагом группы": "Delay before the first step of the group",
  "Номера шагов: ": "Step numbers: ",
  "Выбор изменился. Открой подтверждение заново.": "Selection changed. Reopen the confirmation.",
  "После переноса макросы станут общими.": "Moved macros will become Common macros.",
  "Все перечисленные макросы будут удалены.": "All listed macros will be deleted.",
  "Нет активного профиля": "No active profile",
  "Редактировать паузы": "Edit delays",
  "Разные паузы": "Different delays",
  "Новая пауза для всех выбранных шагов": "New delay for all selected steps",
  "VK — код клавиши, SC — код её физического положения.": "VK is the key code; SC is the physical scan code.",
  "Коды клавиши (дополнительно)": "Key codes (advanced)",
  "Файл": "File",
  "Настройки…": "Settings…",
  "Настройки программы": "Application settings",
  "Управление программой": "Application controls",
  "Настройки": "Settings",
  "Уведомлять об активации профиля": "Notify when an application profile activates",
  "Автоматически выбирать профиль при записи": "Automatically select profile when recording",
  "Устанавливать обновления автоматически": "Install updates automatically",
  "При запуске программа может перезапуститься для установки новой версии.": "The app may restart at startup to install a new version.",
  "При включении этой настройки окно будет скрыто в трее при следующем запуске.": "When enabled, the window will be hidden in the system tray on the next launch.",
  "Макрос": "Macro",
  "Макросы": "Macros",
  "Удалить макрос": "Delete macro",
  "Профиль": "Profile",
  "Справка": "Help",
  "Выход": "Exit",
  "Переименовать": "Rename",
  "Сменить клавишу": "Change hotkey",
  "Копировать": "Copy",
  "Удалить": "Delete",
  "Нажать клавишу": "Key down",
  "Клавиша: ": "Key: ",
  "Удержание: ": "Hold: ",
  "Удержание, мс:": "Hold, ms:",
  "Подробно": "Details",
  "Кратко": "Compact",
  "Отпустить клавишу": "Key up",
  "Действие клавиатуры": "Keyboard action",
  "Настройки макроса": "Macro settings",
  "Сохранять раскладку при воспроизведении": "Use recorded keyboard layouts",
  "При воспроизведении используются раскладки, сохранённые при записи. Например, латинские буквы останутся латинскими при активной русской раскладке. Для старых шагов без данных используется текущая раскладка.": "Playback uses the keyboard layouts saved during recording. For example, Latin letters stay Latin even when the Russian layout is active. Older steps without layout data use the current layout.",
  "Коды VK и SC сохраняются отдельно.": "VK and SC codes are stored separately.",
  "Укажи допустимые коды VK/SC и паузу 0–600000 мс.": "Enter valid VK/SC codes and a delay of 0–600000 ms.",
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
  "Макросов пока нет — ": "No macros — ",
  " для записи": " to record",
  "Макросов пока нет": "No macros yet",
  "Добавить": "Add",
  "Шаги макроса:": "Macro steps:",
  "Действие": "Action",
  "Пауза перед": "Delay before",
  "Дублировать": "Duplicate",
  "Вверх": "Up",
  "Вниз": "Down",
  "Удалить шаг": "Delete step",
  "Отменить": "Undo",
  "Готово": "Ready",
  "Запись": "Recording",
  "Воспроизведение": "Playing",
  "Приостановлено": "Paused",
  "Ожидание отпускания клавиши": "Waiting for key release",
  "Отпусти клавишу или кнопку": "Release the key or button",
  " — отмена запуска": " — cancel launch",
  "Установка обновления": "Installing update",
  "Ошибка регистрации клавиш": "Hotkey registration error",
  " — запись": " — record",
  " — остановить воспроизведение": " — stop playback",
  " — сохранить": " — save",
  " — отменить": " — cancel",
  "Закрыть": "Close",
  "Сохранить запись": "Save recording",
  "Сохранить": "Save",
  "Демонстрационный режим HTML: открой через AHK.": "HTML demo mode: open via AutoHotkey.",
  "Ошибка связи с AHK: ": "AHK connection error: ",
  "Шагов пока нет": "No steps yet",
  "Шагов: ": "Steps: ",
  " · Повторов: ": " · Repeats: ",
  "мс": "ms",
  "Горячая клавиша нового макроса": "Hotkey for new macro",
  "Сменить горячую клавишу": "Change hotkey",
  "Сначала нажми допустимую клавишу или кнопку.": "Press a valid key or button first.",
  "Эта клавиша зарезервирована. Выбери другую.": "This hotkey is reserved. Choose another.",
  "Горячие клавиши управления": "Control hotkeys",
  "Запись / сохранение": "Record / save",
  "Отмена записи": "Cancel recording",
  "Остановка макроса": "Stop macro",
  "Нажми сочетание…": "Press a shortcut…",
  "По умолчанию": "Reset defaults",
  "Используй Ctrl или Alt с буквой, цифрой или F1–F24.": "Use Ctrl or Alt with a letter, digit or F1–F24.",
  "Служебные сочетания должны различаться.": "Control hotkeys must be different.",
  "Совпадение с макросами: ": "Conflicting macros: ",
  "Служебные сочетания имеют приоритет. Назначения макросов сохраняются.": "Control hotkeys take priority. Macro bindings are preserved.",
  "Приоритет служебной клавиши": "Control hotkey priority",
  "Эта комбинация назначена служебному действию.": "This hotkey is assigned to an application control.",
  "Подтвердить": "Confirm",
  "Изменить паузу": "Edit delay",
  "шагом №": "step #",
  " выбранными шагами": " selected steps",
  "1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.": "1000 ms = 1 second. Changes apply to all selected steps.",
  "Применить": "Apply",
  "Выбери клик или прокрутку мыши.": "Select a click or scroll action.",
  "Левая кнопка": "Left button",
  "Правая кнопка": "Right button",
  "Средняя кнопка": "Middle button",
  "Колесо вверх": "Scroll up",
  "Колесо вниз": "Scroll down",
  "Действие мыши:": "Mouse action:",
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
  "Завершить программу? Во время записи лучше сначала сохранить её сочетанием ": "Exit the application? Save an active recording first using ",
  "Переименовать макрос": "Rename macro",
  "Название:": "Name:",
  "Название не может быть пустым": "Name cannot be empty",
  "Удалить макрос?": "Delete macro?",
  "Будет удалён «": "Delete “",
  "» вместе со всеми ": "” and all its ",
  " шагами.": " steps.",
  "Выбери один шаг.": "Select one step.",
  "Шаг не найден.": "Step not found.",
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
  "Выделено: ": "Selected: ",
  "Неизвестно — устаревшие шаги": "Unknown — obsolete steps",
  "Запись: ": "Recording: ",
  "Записано: ": "Recorded: ",
  "Выполнение: ": "Playing: ",
  "Шаг: ": "Step: ",
  " · Повтор: ": " · Repeat: ",
  "Выбери макрос.": "Select a macro.",
  "Нет активной записи.": "No recording in progress.",
  "Нет изменений для отмены.": "No edits to undo.",
  "Выбери один или несколько шагов.": "Select one or more steps.",
  "Шаг уже первый.": "Step is already first.",
  "Шаг уже последний.": "Step is already last.",
  "Достигнут предел 10 000 шагов.": "The 10,000-step limit has been reached.",
  "Копии превысят предел 10 000 шагов.": "Copies would exceed the 10,000-step limit.",
  "Устаревший шаг: удали его.": "Obsolete step: remove it.",
  "Сохранить запись": "Save recording",
  "Отменить запись": "Cancel recording",
  "Остановить воспроизведение": "Stop playback",
  "Изменить паузу перед выделенными шагами": "Edit delay before selected steps",
  "Выделить все шаги макроса": "Select all macro steps",
  "Редактировать один выбранный шаг": "Edit one selected step",
  "Справка по управлению": "Controls and shortcuts",
  "Закрыть программу": "Exit application",
  "Ошибка: ": "Error: ",
  "Снять выделение": "Clear selection",
  "Ход воспроизведения": "Playback progress",
  "Достигнут предел 1 000 макросов.": "The 1,000-macro limit has been reached.",
  "Профиль:": "Profile:",
  "Профили…": "Profiles…",
  "Общие макросы": "Common macros",
  "Общий": "Common",
  "Приостановить макросы": "Pause macros",
  "Возобновить макросы": "Resume macros",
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
  "Изменить название и настройки": "Change name and settings",
  "Приложение: ": "Application: ",
  "Включён": "Enabled",
  "Включить": "Enable",
  "Отключить": "Disable",
  "Дублировать профиль": "Duplicate profile",
  "Удалить профиль": "Delete profile",
  "Включить профиль": "Enable profile",
  "Отключить профиль": "Disable profile",
  "Выбери приложение": "Select application",
  "Продолжить": "Continue",
  "Клавиша уже занята в этом профиле.": "This hotkey is already assigned in this profile.",
  "Удаление профиля": "Delete profile",
  "Перенести макросы в общий профиль": "Move macros to Common",
  "Удалить профиль вместе с макросами": "Delete profile and its macros",
  "Записываются только действия в одном окне выбранного приложения.": "Only actions in one window of the selected application are recorded.",
  "Все приложения": "All applications",
  "Макросов: ": "Macros: ",
  "Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; служебные сочетания зарезервированы.": "Supported: F1–F24, letters, digits, numpad, navigation keys, XButton1/XButton2 and middle mouse button, including Ctrl/Alt/Shift combinations. Win and system shortcuts are prohibited; application control shortcuts are reserved.",
  "(копия)": "(copy)",
  "Выбор": "Selection",
  "Создать копию": "Duplicate macro",
  "Выделить макрос": "Select macro",
  "Выбрано макросов: ": "Selected macros: ",
  "Выбери макросы слева": "Select macros on the left",
  "Выбери один макрос.": "Select one macro.",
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
  "Горячие клавиши отключены": "Hotkeys disabled",
  "Нет макросов в профиле": "No macros in profile",
  "Шаги": "Steps",
  "Редактировать…": "Edit…",
  "Не учитывает системные задержки.": "Excludes system delays.",
  "Макросы не заменяются.": "Macros are not replaced.",
  "Обновления загружаются из репозитория Gh0StCK/MouseMacro-Manager на GitHub.": "Updates are downloaded from the Gh0StCK/MouseMacro-Manager repository on GitHub.",
  "После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова.": "After confirmation, the application will close, the updater will replace its files and restart it.",
  "Редактирование:": "Editing:",
  "Выбери несколько шагов и нажми «Редактировать…», чтобы изменить их паузы.": "Select multiple steps and choose Edit… to change their delays.",
  "Выделить всё": "Select all",
  "Разделить нажатия и отпускания клавиш": "Separate key presses and releases",
  "Объединить нажатия и отпускания клавиш": "Group key presses and releases",
  "Записать дополнительные шаги": "Record additional steps",
  "Добавить шаги": "Add steps",
  "Редактировать": "Edit",
  "Отменить изменение": "Undo change",
  "Переместить вверх": "Move up",
  "Переместить вниз": "Move down",
  "Копировать / переместить": "Copy / move",
  "Активный профиль: ": "Active profile: ",
  "Длительность: ": "Duration: ",
  "Повторы: 1–1000": "Repeats: 1–1000",
  "Нет шагов.": "No steps.",
  "Нет макросов.": "No macros.",
  "Выбран единственный макрос.": "The only macro is selected.",
  "Сначала включи профиль.": "Enable the profile first.",
  "Профиль отключён": "Profile disabled",
  "Загрузка макроса…": "Loading macro…",
  "Выбери шаги.": "Select steps.",
  "Выбери один шаг или сними выделение.": "Select one step or clear the selection.",
  "Выбери один макрос для редактирования шагов.": "Select one macro to edit its steps.",
  "Выбери макрос": "Select a macro",
  "Редактируемый профиль. Активный зависит от приложения.": "Profile to edit. The active profile depends on the foreground app.",
  "Путь к программе:": "Application path:",
  "Выбрать файл…": "Browse…",
  "Открытые программы:": "Running applications:",
  "Для игр выбирай саму игру, а не лаунчер.": "For games, select the game itself, not its launcher.",
  "Использовать общие макросы": "Use common macros",
  "При конфликте клавиш общий макрос имеет приоритет.": "Common macros take priority on hotkey conflicts.",
  "Укажи путь к программе.": "Enter the application path.",
  "В профиль:": "Destination profile:",
  "При конфликте клавиш перенос отменяется.": "A hotkey conflict cancels the move.",
  "Запускать в трее": "Start in tray",
  "Язык": "Language",
  "Сохрани или отмени изменения.": "Save or discard changes first.",
  "Изменить паузы": "Edit delays",
  "Пауза перед шагом, мс:": "Delay before step, ms:",
  "Пауза перед ": "Delay before ",
  "Шаг №": "Step #",
  "X:": "X:",
  "Y:": "Y:",
  "Коды клавиши (HEX)": "Key codes (HEX)",
  "Пауза: 0–600 000 мс.": "Delay: 0–600,000 ms.",
  "Нажми клавишу, сочетание или дополнительную кнопку мыши.": "Press a key, combination or extra mouse button.",
  "Выбери клавишу": "Choose a hotkey",
  "Одиночная буква заменяет обычный ввод в активном профиле.": "A single-letter hotkey replaces normal typing in the active profile.",
  "Проверка обновлений…": "Checking for updates…",
  "Программа перезапустится после обновления. Макросы сохранятся.": "The application will restart after updating. Your macros will be preserved.",
  "Макросы сохранятся.": "Your macros will be preserved.",
  "Воспроизведение не запущено.": "No playback in progress.",
  "Чтобы удалить все шаги, удали макрос.": "To delete all steps, delete the macro.",
  "Начать запись": "Start recording",
  "Enter — подтвердить · Esc — отменить": "Enter — confirm · Esc — cancel",
  "Удержание: 0–600 000 мс.": "Hold: 0–600,000 ms.",
  "1000 мс = 1 с.": "1000 ms = 1 s.",
  " — запись и сохранение": " — record and save",
  " — отмена записи": " — cancel recording",
  " — остановка макроса": " — stop macro",
  "Запуск — назначенной клавишей.": "Run using the assigned hotkey.",
  "Записываются клики, прокрутка и клавиатура. Не вводи пароли во время записи.": "Records clicks, scrolling and keyboard input. Do not enter passwords while recording.",
  "Паузы сохраняются перед следующими шагами.": "Delays are carried over to the next steps.",
  "Шагов к удалению: ": "Steps to delete: ",
  "Защита при вводе текста":"Typing protection",
  "Защита ввода активна":"Typing protection active",
  "Пока ввод активен, макросы и запуск записи с клавиатуры отключены. Одинаковая клавиша переключает режим.":"Typing blocks macro triggers and the recording shortcut. A shared key toggles protection.",
  "Начало ввода":"Start typing",
  "Завершение ввода":"Finish typing",
  "Добавить клавишу":"Add key",
  "Клавиши защиты имеют приоритет над совпадающими макросами.":"Protection shortcuts override matching macros.",
  "Наблюдение за вводом (тест)":"Observe typing (test)",
  "Признаки печати и игры попадут в локальный журнал без текста. Автопереключения нет. Отчёт и сброс в трее.":"Local signals only, without text or automatic switching. Report and reset in the tray.",
  "Выбери другую клавишу. Максимум 10 назначений.":"Choose another key. Maximum 10 shortcuts.",
  "Укажи клавиши для обеих строк без служебных сочетаний.":"Set both rows without using control shortcuts.",
  "Макросов к удалению: ": "Macros to delete: "
};
const patternSpecials = String.fromCharCode(92)+'^$.*+?()[]{}|';
const englishPattern = new RegExp(Object.keys(EN).sort((a,b)=>b.length-a.length).map(key=>Array.from(key,c=>patternSpecials.includes(c)?String.fromCharCode(92)+c:c).join('')).join('|'),'g');
function tr(text){return interfaceLanguage==='en'?String(text).replace(englishPattern,key=>EN[key]):String(text);}
function loc(parts,...values){return parts.reduce((out,part,i)=>out+tr(part)+(i<values.length?String(values[i]):''),'');}
// END UI TRANSLATIONS

const $ = (s) => document.querySelector(s);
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
}

let S = {macros:[],selected:0,steps:[],rows:[],recording:false,playing:false,version:'—'};
let compactSteps=true;
let selection = [], anchor = 0, modalAction = null, keyCaptureListener = null, keyMouseCaptureListener = null, keyMouseReleaseListener = null, keyWheelCaptureListener = null, keyPickerActive=false;
let macroSelection=[],macroAnchor=0,macroScope=null,nativePrimary=0,pendingPrimary=0;
let lastTableDataKey = null;
let macroSort={column:"",direction:1};
const macroCollator=new Intl.Collator(["ru","en"],{numeric:true,sensitivity:"base"});
let timing = {ms:0,obsolete:false};
let activityState = null;
let modalReturnFocus = null;
let modalFocusTimer = null;
let lastMacroMarkup = null;
let lastStepMarkup = null; // Preserve row DOM between clicks so dblclick can fire.
let lastMacroSelectionKey=null,lastStepSelectionKey=null;
let groupedStepsCache=null;
let repeatExpanded=new Set(),repeatMacroId=0,repeatViewRevision=0;
const host = !!(window.chrome && window.chrome.webview && window.chrome.webview.hostObjects);
function call(cmd,...args){if(!host){toast(tr('Демонстрационный режим HTML: открой через AHK.'),'info');return;}try{window.chrome.webview.hostObjects.sync.Action(cmd,...args.map(x=>String(x??'')));}catch(e){toast(tr('Ошибка связи с AHK: ')+e.message,'error');}}
const noticePriority={info:1,success:1,warning:2,error:3};
function toast(txt,kind='warning'){
 kind=Object.hasOwn(noticePriority,kind)?kind:'info';
 const t=$('#toast');
 if(toast.active&&noticePriority[kind]<noticePriority[toast.active]){
  // Keep the latest useful lower-priority message, not an unbounded queue.
  if(!toast.pending||noticePriority[kind]>=noticePriority[toast.pending.kind])toast.pending={txt,kind};
  return;
 }
 toast.active=kind;
 toast.pending=null;
 t.textContent=txt;
 t.dataset.kind=kind;
 t.style.display='block';
 clearTimeout(toast.timer);
 toast.timer=setTimeout(finishToast,kind==='error'||kind==='warning'?7000:4000);
}
function finishToast(){
 const pending=toast.pending;
 toast.active=null;
 toast.pending=null;
 $('#toast').style.display='none';
 if(pending)toast(pending.txt,pending.kind);
}
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
function selectedMacro(){return S.macros.find(m=>m.id===S.selected)}
function displayKey(k){const raw=String(k||'');const names={'^':'Ctrl','!':'Alt','+':'Shift','#':'Win'};let i=0,parts=[];while(i<raw.length&&names[raw[i]])parts.push(names[raw[i++]]);return [...parts,raw.slice(i)].filter(Boolean).join(' + ')||'—'}
const defaultServiceKeys=Object.freeze({record:'^!r',cancel:'^!esc',stop:'^f9'});
const serviceRoles=['record','cancel','stop'];
function serviceKeys(){return S.serviceKeys||defaultServiceKeys}
function serviceKeyLabel(key){
 const k=canonicalKey(key),base=k.replace(/^[\^!+]+/,'');
 return (k.includes('^')?'Ctrl+':'')+(k.includes('!')?'Alt+':'')+(k.includes('+')?'Shift+':'')+(base==='esc'?'Esc':base.toUpperCase());
}
function serviceKeyText(role){return serviceKeyLabel(serviceKeys()[role])}
function isServiceHotkey(key){
 if(!key)return false;
 const k=canonicalKey(key),controls=serviceKeys(); // Native state and defaults are canonical.
 return k===controls.record||k===controls.cancel||k===controls.stop;
}
function serviceCaption(role,text){return serviceKeyText(role)+tr(text)}

// Nominal schedule includes the click hold, but not OS delays.
function estimateTiming(steps,repeats){
 let target=0,elapsed=0,obsolete=false;
 for(const step of steps){
  target+=Number(step.delay)||0;
  elapsed=Math.max(elapsed,target);
  if(step.type==='macro_call'){
   const duration=step.callDuration??S.macros.find(m=>m.id===step.targetId)?.duration;
   if(duration==null)obsolete=true;
   else {elapsed+=Number(duration)*(step.callRepeat||1);target=elapsed;}
  }
  else if(step.type==='image_click'||step.type==='wait_image')obsolete=true;
  else if(step.type!=='wheel'&&step.type!=='key_down'&&step.type!=='key_up')elapsed+=50;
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
 transferProfile:'Копировать / переместить',
 selectMacros:'Выделить всё',
 macroSettings:'Настройки макроса',
 manageProfiles:'Управление профилями',pauseMacros:'Приостановить макросы',toggleMacro:'Отключить макрос',
 stop:'Остановить воспроизведение',
 rename:'Переименовать',rekey:'Сменить клавишу',
 deleteMacro:'Удалить макрос',addClicks:'Записать дополнительные шаги',insertMacro:'Вставить макрос',createComposite:'Создать составной макрос',openNested:'Открыть вложенный макрос',
 duplicateStep:'Дублировать',
 selectAll:'Выделить всё',editStep:'Редактировать',deleteStep:'Удалить',
 undoStep:'Отменить изменение',moveUp:'Переместить вверх',
 moveDown:'Переместить вниз',help:'Справка',about:'О программе',
 settings:'Настройки программы',checkUpdate:'Проверить обновления',exit:'Закрыть программу'
};
// UI grouping does not change the stored physical events or their timing.
function stepGroups(steps=S.steps,compact=compactSteps){
 // Native table revisions change whenever step content changes. Do not retain
 // ad hoc arrays passed by callers or cache mutable demo fixtures without a key.
 const cacheable=steps===S.steps&&S.dataKey!=null;
 if(cacheable&&groupedStepsCache?.steps===steps&&groupedStepsCache.key===S.dataKey&&groupedStepsCache.compact===compact)return groupedStepsCache.groups;
 const groups=[];
 for(let i=0;i<steps.length;i++){
  const first=steps[i],second=steps[i+1];
  const paired=compact&&first.type==='key_down'&&second?.type==='key_up'&&
   second.n===first.n+1&&first.vk===second.vk&&first.sc===second.sc&&
   (first.layout||'')===(second.layout||'');
  groups.push({first,last:paired?second:first,release:paired?second:null});
  if(paired)i++;
 }
 if(cacheable)groupedStepsCache={steps,key:S.dataKey,compact,groups};
 return groups;
}
function groupIds(g){return g.members?g.members.flatMap(groupIds):g.release?[g.first.n,g.last.n]:[g.first.n];}
// Only complete, equivalent actions may be folded. Long recorded pauses stay
// visible; the original event sequence and all individual delays are untouched.
function repeatSignature(g){
 const s=g.first;
 if(g.release&&Number.isInteger(s.vk)&&Number.isInteger(s.sc))return JSON.stringify(['tap',s.vk,s.sc,s.layout||'']);
 if(['wheel','click'].includes(s.type)&&s.button&&Number.isFinite(s.x)&&Number.isFinite(s.y))return JSON.stringify([s.type,s.button,s.x,s.y]);
 return '';
}
function repeatRuns(groups=stepGroups()){
 const cached=groupedStepsCache?.groups===groups?groupedStepsCache:null;
 if(cached?.runs)return cached.runs;
 const runs=[];
 for(let i=0;i<groups.length;){
  const first=groups[i],signature=compactSteps?repeatSignature(first):'';
  let j=i+1;
  while(signature&&j<groups.length&&groups[j].first.n===groups[j-1].last.n+1&&
   Number(groups[j].first.delay)<1000&&repeatSignature(groups[j])===signature)j++;
  if(j===i+1)runs.push({group:first,number:i+1});
  else {
   const members=groups.slice(i,j),last=members[members.length-1].last;
   runs.push({group:{first:first.first,last,members},number:i+1,end:j,key:first.first.n+':'+last.n+':'+signature});
  }
  i=j;
 }
 if(cached)cached.runs=runs;
 return runs;
}
function visibleStepBlocks(groups=stepGroups()){
 if(repeatMacroId!==S.selected){repeatMacroId=S.selected;repeatExpanded.clear();repeatViewRevision++;}
 const runs=repeatRuns(groups);
 if(runs.length===groups.length)return groups;
 const selected=new Set(selection);
 return runs.flatMap(run=>{
  const g=run.group;
  if(!g.members)return [g];
  // A native edit/undo can select only part of a run. Reveal it rather than
  // silently broadening that selection to the other repetitions.
  if(!repeatExpanded.has(run.key)&&selection.length){
   const ids=groupIds(g),count=ids.filter(id=>selected.has(id)).length;
   if(count&&count<ids.length){repeatExpanded.add(run.key);repeatViewRevision++;}
  }
  return repeatExpanded.has(run.key)?g.members:[g];
 });
}
function selectedStepBlocks(blocks=visibleStepBlocks()){
 if(!selection.length)return [];
 if(groupedStepsCache?.groups===blocks)return selectedStepGroups(blocks);
 const ids=new Set(selection);
 return blocks.filter(g=>ids.has(g.first.n));
}
function toggleRepeat(n){
 if(S.recording||S.playing||pendingPrimary)return;
 const run=repeatRuns().find(r=>r.group.members&&r.group.first.n===n);
 if(!run)return;
 if(repeatExpanded.has(run.key)){
  repeatExpanded.delete(run.key);
  const ids=new Set(groupIds(run.group)),inside=selection.filter(id=>ids.has(id));
  // Do not hide a partial selection or turn it into a selection of the whole run.
  if(inside.length&&inside.length!==ids.size){
   selection=selection.filter(id=>!ids.has(id));anchor=selection[0]||0;
   call('selectSteps',selection.join(','));
  }
 }else repeatExpanded.add(run.key);
 repeatViewRevision++;
 render();
 $('#step-list [data-repeat-toggle="'+n+'"]')?.focus?.();
}
function selectedStepGroups(groups=stepGroups(),ids=selection){
 if(!ids.length)return [];
 // Sparse selections in long, revision-cached tables need not scan every row.
 // Dense selections and arbitrary caller-supplied arrays use the linear path.
 if(groupedStepsCache?.groups===groups&&groups.length>=128&&ids.length*8<groups.length){
  if(!groupedStepsCache.rowIndex){
   const index=new Map();
   groups.forEach((g,i)=>{index.set(g.first.n,i);if(g.release)index.set(g.last.n,i);});
   groupedStepsCache.rowIndex=index;
  }
  const index=groupedStepsCache.rowIndex,positions=new Set();
  for(const id of ids){const i=index.get(id);if(i!==undefined)positions.add(i);}
  return [...positions].sort((a,b)=>a-b).map(i=>groups[i]);
 }
 const selected=new Set(ids);
 return groups.filter(g=>selected.has(g.first.n)||selected.has(g.last.n));
}
function normalizeStepSelection(ids,groups=stepGroups()){
 return selectedStepGroups(groups,ids).flatMap(groupIds);
}
function displayStepNumber(n){const index=stepGroups().findIndex(g=>g.first.n===n||g.last.n===n);return index<0?n:index+1;}
function shortKeyLabel(s){
 return String(s.detail||'').replace(/^(?:Нажать клавишу|Отпустить клавишу|Key down|Key up): /,'').replace(/ \(VK [0-9A-F]{2}, SC [0-9A-F]{3}\)(?: — HKL .*)?$/i,'');
}
function commandContext(shown=visibleMacros(),chosen=chosenMacros(shown),selectedGroups=selectedStepGroups(),selectedBlocks=selectedStepBlocks()){
 return {shown,chosen,number:chosen.length,canCopy:S.macros.length+chosen.length<=1000,
  moveTargets:transferTargets(chosen,true),togglePlan:macroTogglePlan(chosen),busy:S.recording||S.playing,count:S.steps.length,n:selectedGroups.length,rawN:selection.length,selectedGroups,selectedBlocks};
}
function unavailableReason(action,macro=selectedMacro(),context=commandContext()){
 const {busy,count,n,rawN,number,shown,canCopy,moveTargets,chosen,selectedGroups,selectedBlocks}=context;
 if(action==='stop')return S.playing?'':'Воспроизведение не запущено.';
 if(['help','about','exit'].includes(action))return '';
 if(busy)return 'Сначала заверши запись или воспроизведение.';
 if(['checkUpdate','manageProfiles','pauseMacros','settings'].includes(action))return '';
 if(action==='createComposite')return S.macros.length>=1000?'Достигнут предел 1 000 макросов.':!S.macros.length?'Нет доступных макросов.':'';
 if(action==='selectMacros')return !shown.length?'Нет макросов.':shown.length===1&&number===1?'Выбран единственный макрос.':'';
 if(!number)return 'Выбери макрос.';
 if(action==='transferProfile')return canCopy||moveTargets.length?'':'Копии превысят предел 1 000 макросов.';
 if(action==='deleteMacro')return '';
 if(action==='toggleMacro')return (context.togglePlan||macroTogglePlan(chosen)).blocked?'Сначала включи профиль.':'';
 if(number!==1||pendingPrimary)return 'Выбери один макрос.';
 if(action==='undoStep')return S.canUndo?'':'Нет изменений для отмены.';
 if(!macro)return 'Выбери макрос.';
 if(action==='selectAll'&&!count)return 'Нет шагов.';
 if(action==='addClicks'||action==='insertMacro'){
  if((action==='insertMacro'?selectedBlocks.length:n)>1)return 'Выбери один шаг или сними выделение.';
  if(count>=10000)return 'Достигнут предел 10 000 шагов.';
 }
 if(action==='openNested'&&(n!==1||selectedGroups[0]?.first.type!=='macro_call'))return 'Выбери один вложенный макрос.';
 if(['duplicateStep','editStep','deleteStep'].includes(action)&&!n)return 'Выбери шаги.';
 if(action==='duplicateStep'&&count+rawN>10000)return 'Копии превысят предел 10 000 шагов.';
 if(action==='deleteStep'&&rawN>=count)return 'Чтобы удалить все шаги, удали макрос.';
 if(['moveUp','moveDown'].includes(action)&&selectedBlocks.length!==1)return 'Выбери один шаг.';
 if(action==='moveUp'&&selection[0]===1)return 'Шаг уже первый.';
 if(action==='moveDown'&&selection[selection.length-1]===count)return 'Шаг уже последний.';
 if(action==='editStep'&&selectedGroups.some(g=>['image_click','wait_image'].includes(g.first.type)))return 'Устаревший шаг: удали его.';
 return '';
}
// The footer is a live state indicator, never a history of operations.
function renderRuntimeStatus(){
 const state=S.recording?['recording','Запись']:
  S.playing?['playing','Воспроизведение']:
  S.updating?['updating','Установка обновления']:
  S.runtimeReady===false?['error','Ошибка регистрации клавиш']:
  S.paused?['paused','Приостановлено']:
  S.guardCount?['paused','Защита ввода активна']:
  S.pendingPlayback?['waiting','Отпусти клавишу или кнопку']:
  S.checkingUpdate?['checking','Проверка обновлений']:['ready','Готово'];
 $('#lamp').className='state-lamp '+state[0];
 $('#status').textContent=tr(state[1]);
 $('#status').title=$('#status').textContent;
 const update=$('#update-available'),available=String(S.updateAvailable||'');
 update.hidden=!available||!!(S.recording||S.playing||S.updating);
 update.disabled=!!S.checkingUpdate;
 update.textContent=tr('Доступно обновление');
 update.title=tr('Доступно обновление')+(available?': '+available:'');
 update.setAttribute('aria-label',update.title);
}
function refreshActivity(){
 const d=activityState;
 const active=d&&((d.mode==='playing'&&S.playing)||(d.mode==='recording'&&S.recording));
 $('#activity').hidden=!active;
 if(!active)return;
 const recording=d.mode==='recording';
 $('#activity-label').textContent=d.name;
 const count=compactSteps?(d.compactCount??d.count):d.count;
 const step=compactSteps?(d.compactStep??d.step):d.step;
 const steps=compactSteps?(d.compactSteps??d.steps):d.steps;
 $('#activity-detail').textContent=recording?tr('Записано: ')+count:
  tr('Шаг: ')+step+'/'+steps+(d.repeats>1?tr(' · Повтор: ')+d.repeat+'/'+d.repeats:'');
 const bar=$('#activity-progress');
 bar.hidden=recording;
 if(!recording){
  bar.max=Math.max(1,steps*d.repeats);
  bar.value=Math.max(0,compactSteps?(d.compactCompleted??((d.repeat-1)*steps+step-1)):(d.completed??((d.repeat-1)*steps+step-1)));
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
function macroTogglePlan(macros){
 const enable=macros.some(m=>m.enabled===false);
 const targets=macros.filter(m=>enable?m.enabled===false:m.enabled!==false);
 return {enable,targets,blocked:enable&&targets.some(m=>profileById(macroProfile(m))?.enabled===false)};
}
function sortedMacroGroup(macros){
 const {column,direction}=macroSort;
 if(!column)return macros;
 const value=m=>column==='name'?m.name:column==='key'?displayKey(m.key):(compactSteps?(m.compactCount??m.count):m.count);
 return macros.sort((a,b)=>direction*(column==='count'?value(a)-value(b):macroCollator.compare(value(a),value(b))));
}
function visibleMacros(){
 const own=sortedMacroGroup(S.macros.filter(m=>macroProfile(m)===currentProfile()));
 return currentProfile()!==1&&S.showCommon!==false?own.concat(sortedMacroGroup(S.macros.filter(m=>macroProfile(m)===1))):own;
}
function toggleMacroSort(column){
 if(!['name','key','count'].includes(column))return;
 if(macroSort.column===column)macroSort.direction*=-1;
 else macroSort={column,direction:1};
 render();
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
 selection=normalizeStepSelection(ids);
 anchor=preferred||selection[0]||0;
 call('selectSteps',selection.join(','));render();
}
function chooseStep(id,toggle=false,range=false){
 const blocks=visibleStepBlocks();
 const visible=blocks.map(g=>g.first.n),selected=selectedStepBlocks(blocks).map(g=>g.first.n);
 const anchorGroup=blocks.find(g=>anchor>=g.first.n&&anchor<=g.last.n);
 const result=nextRowSelection(visible,selected,anchorGroup?.first.n||0,id,toggle,range);
 const wanted=new Set(result.ids);
 changeStepSelection(blocks.filter(g=>wanted.has(g.first.n)).flatMap(groupIds),result.anchor);
}
function transferTargets(macros=chosenMacros(),move=false){
 if(!move)return profileList();
 const owners=new Set(macros.map(m=>macroProfile(m)));
 return profileList().filter(p=>!owners.has(p.id));
}
function buildTransferPlan(macros,target){
 const reserved=new Set(S.macros.filter(m=>macroProfile(m)===target&&m.key).map(m=>canonicalKey(m.key)));
 const entries=macros.map(m=>({id:m.id,name:m.name,key:m.key,conflict:false}));
 for(const entry of entries){
  const key=canonicalKey(entry.key);
  if(!entry.key)continue;
  if(!key||reserved.has(key)){entry.conflict=true}
  else reserved.add(key);
 }
 return {entries,reserved};
}
function scopedKeys(){
 return new Set(currentProfile()!==1&&S.showCommon!==false?S.macros.filter(m=>macroProfile(m)===1&&macroEnabled(m)&&m.key).map(m=>canonicalKey(m.key)):[]);
}
function macroShadowed(m,keys){return !!m.key&&macroProfile(m)!==1&&macroEnabled(m)&&keys.has(canonicalKey(m.key))}
function macroOrigin(m,keys,controlConflict=isServiceHotkey(m.key)){
 return m.enabled===false?tr('Отключён'):profileById(macroProfile(m))?.enabled===false?tr('Профиль отключён'):controlConflict?tr('Приоритет служебной клавиши'):macroShadowed(m,keys)?tr('Приоритет общего'):'';
}
function profileOptionMarkup(profiles){return profiles.map(p=>'<option value="'+p.id+'">'+esc((p.id===1?tr('Общий'):p.name)+(p.enabled===false?' — '+tr('Отключён'):''))+'</option>').join('')}
function profileOptions(exclude=0){return profileOptionMarkup(profileList().filter(p=>p.id!==exclude))}
function renderProfiles(){
 const picker=$('#profile-select'),options=profileOptions();
 if(picker.innerHTML!==options)picker.innerHTML=options;
 picker.value=String(currentProfile());
 const busy=!!(S.recording||S.playing);
 picker.disabled=busy;
 const pause=$('[data-action="pauseMacros"]');
 pause.classList.toggle('paused',!!S.paused);
 pause.setAttribute('aria-pressed',String(!!S.paused));
 const active=S.paused||S.recording||S.playing||S.updating||S.runtimeReady===false?0:S.activeProfile;
 $('#active-profile').textContent=tr('Активный профиль: ')+(active?profileName(active):'—');
 $('#active-profile').title=active?$('#active-profile').textContent:tr(S.paused||S.recording||S.playing||S.updating||S.runtimeReady===false?'Горячие клавиши отключены':'Нет активного профиля');
}
function profileConflict(key,profileId,skip=0){return !!key&&S.macros.some(m=>m.id!==skip&&macroProfile(m)===Number(profileId)&&canonicalKey(m.key)===canonicalKey(key))}
function profileKeyHint(key,profileId,skip=0){
 if(!key)return '';
 if(isServiceHotkey(key))return tr('Эта комбинация назначена служебному действию.');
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
function guardForm(profile,id){
 const [on,observe,begin,end]=(profile?.guardSpec||'0|0|enter|enter,esc').split('|');
 const keys=[begin,end].map(s=>s.split(',').filter(Boolean));
 const html=loc`<div class="settings-section"><label class="setting-check"><input type="checkbox" id="guard-on"> Защита при вводе текста</label>
 <div id="guard-body" hidden>
 <p class="hint">Пока ввод активен, макросы и запуск записи с клавиатуры отключены. Одинаковая клавиша переключает режим.</p>
 <div class="guard-row"><span>Начало ввода</span><div id="guard-0"></div></div>
 <div class="guard-row"><span>Завершение ввода</span><div id="guard-1"></div></div>
 <p id="guard-conflict" class="hint" hidden>Клавиши защиты имеют приоритет над совпадающими макросами.</p>
 <button type="button" id="guard-defaults">По умолчанию</button>
 <label class="setting-check"><input type="checkbox" id="guard-observe"> Наблюдение за вводом (тест)</label>
 <p class="hint">Признаки печати и игры попадут в локальный журнал без текста. Автопереключения нет. Отчёт и сброс в трее.</p></div></div>`;
 function draw(){
  $('#guard-body').hidden=!$('#guard-on').checked;
  $('#guard-conflict').hidden=!S.macros.some(m=>[1,id].includes(macroProfile(m))&&keys.some(list=>list.includes(canonicalKey(m.key))));
  keys.forEach((list,i)=>{
   const row=$('#guard-'+i);
   row.innerHTML=list.map(k=>'<button type="button">'+esc(displayKey(k))+' ×</button>').join('')+'<button type="button" aria-label="'+tr('Добавить клавишу')+'">＋</button>';
   list.forEach((k,j)=>row.children[j].onclick=()=>{list.splice(j,1);draw()});
   const add=row.lastElementChild;
   add.onclick=()=>{
    add.focus();add.textContent=tr('Нажми сочетание…');
    add.onblur=()=>{add.onkeydown=null;add.textContent='＋'};
    add.onkeydown=e=>{
     e.stopPropagation();e.preventDefault();
     if(e.repeat||e.isComposing)return;
     const raw=keyName(e);if(!raw)return;
     const key=canonicalKey(raw);
     if(!/^\^?!?\+?(enter|numpadenter|esc|space|tab|backspace|[a-z0-9]|f([1-9]|1[0-9]|2[0-4]))$/.test(key)||isServiceHotkey(key)||list.length>=10)
      return toast(tr('Выбери другую клавишу. Максимум 10 назначений.'));
     if(!list.includes(key))list.push(key);
     draw();
    };
   };
  });
 }
 return {html,init(){
  $('#guard-on').checked=on==='1';$('#guard-observe').checked=observe==='1';
  $('#guard-on').onchange=draw;
  $('#guard-defaults').onclick=()=>{keys[0]=['enter'];keys[1]=['enter','esc'];draw()};
  draw();
 },value(){
  const enabled=$('#guard-on').checked;
  if(enabled&&keys.some(list=>!list.length||list.some(isServiceHotkey)))return '';
  return [enabled?1:0,$('#guard-observe').checked?1:0,...keys.map(k=>k.join(','))].join('|');
 }};
}
function profileForm(id=0,duplicate=0){
 const original=profileById(id),copy=profileById(duplicate);
 const label=id?'Редактировать профиль':duplicate?'Дублировать профиль':'Новый профиль';
 const name=original?.name||(copy?profileName(copy.id)+' '+tr('(копия)'):'');
 const body=fld(tr('Название:'),'profile-name',name)+
  '<div class="form-row"><label for="profile-path">'+tr('Путь к программе:')+'</label><div class="fileline"><input id="profile-path" type="text" value="'+esc(original?.exePath||'')+'"><button id="profile-browse">'+tr('Выбрать файл…')+'</button></div></div>'+
  '<div class="form-row"><label for="profile-running">'+tr('Открытые программы:')+'</label><select id="profile-running"><option value="">'+tr('Выбери приложение')+'</option></select></div><p class="hint">'+tr('Для игр выбирай саму игру, а не лаунчер.')+'</p>';
 const commonSetting='<label class="setting-check"><input id="profile-include-common" type="checkbox" '+((original||copy)?.includeCommon!==false?'checked':'')+'> '+tr('Использовать общие макросы')+'</label><p class="hint">'+tr('При конфликте клавиш общий макрос имеет приоритет.')+'</p>';
 const guard=guardForm(original||copy,id);
 openModal(tr(label),body+commonSetting+guard.html,()=>{
  const n=$('#profile-name').value.trim(),path=$('#profile-path').value.trim();
  if(!n)return toast(tr('Название не может быть пустым'));
  if(!path)return toast(tr('Укажи путь к программе.'));
  const spec=guard.value();
  if(!spec)return toast(tr('Укажи клавиши для обеих строк без служебных сочетаний.'));
  call('profileSave',id,n,path,duplicate,$('#profile-include-common').checked?'1':'0',spec);
 },{wide:true});
 guard.init();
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
function macroIdentity(m){
 return '<strong>'+esc(m.name)+'</strong><span>'+esc(profileName(macroProfile(m)))+' · '+esc(displayKey(m.key))+'</span>';
}
function macroIdentityList(items,label='Выбранные макросы'){
 return '<ul class="delete-macro-list" tabindex="0" aria-label="'+esc(tr(label))+'">'+items.map(m=>'<li>'+macroIdentity(m)+'</li>').join('')+'</ul>';
}
function macroIdentityHeader(m){return m?'<p class="modal-object">'+macroIdentity(m)+'</p>':'';}
function deleteProfileModal(id){
 const items=S.macros.filter(m=>macroProfile(m)===id),count=items.length;
 const choices=count?'<div class="form-row"><label><input type="radio" name="profile-delete" value="move" checked> '+tr('Перенести макросы в общий профиль')+'</label><label><input type="radio" name="profile-delete" value="delete"> '+tr('Удалить профиль вместе с макросами')+'</label></div><p id="profile-delete-hint" class="hint"></p>':'';
 openModal(tr('Удаление профиля'),'<p><strong>'+esc(profileName(id))+'</strong> · '+tr('Макросов: ')+count+'</p>'+(count?macroIdentityList(items,'Затрагиваемые макросы'):'')+choices,()=>{
  const mode=count?$('input[name="profile-delete"]:checked')?.value:'delete';
  if(mode)call('profileDelete',id,mode);
 },{okText:tr('Удалить профиль'),wide:true});
 if(count){
  const update=()=>{
   const move=$('input[name="profile-delete"]:checked')?.value==='move';
   $('#profile-delete-hint').textContent=tr(move?'После переноса макросы станут общими.':'Все перечисленные макросы будут удалены.')+(move?' '+tr('При конфликте клавиш перенос отменяется.'):'');
  };
  document.querySelectorAll('input[name="profile-delete"]').forEach(input=>input.onchange=update);
  update();
 }
}
function manageProfilesModal(){
 openModal(tr('Управление профилями'),'<div class="form-row"><label for="manage-profile">'+tr('Профиль:')+'</label><select id="manage-profile">'+profileOptions()+'</select></div><p id="managed-profile-info" class="hint"><span id="managed-profile-app"></span><span id="managed-profile-summary"></span></p><div class="profile-actions"><button id="profile-edit" class="default">'+tr('Изменить название и настройки')+'</button><button id="profile-new">'+tr('Новый профиль')+'</button><button id="profile-duplicate">'+tr('Дублировать')+'</button><button id="profile-toggle"></button><button id="profile-delete" class="danger">'+tr('Удалить')+'</button></div>',null,{wide:true,noOK:true,cancelText:tr('Закрыть')});
 const select=$('#manage-profile'),id=()=>Number(select.value);
 const update=()=>{
  const profile=profileById(id());
  const path=profile?.exePath||'',enabled=profile?.enabled!==false,app=$('#managed-profile-app');
  app.textContent=id()===1?tr('Все приложения'):tr('Приложение: ')+(path.split(/[\\/]/).pop()||path);
  app.title=path;
  $('#managed-profile-summary').textContent=tr('Макросов: ')+S.macros.filter(m=>macroProfile(m)===id()).length+' · '+tr(enabled?'Включён':'Отключён');
  $('#profile-edit').disabled=id()===1;
  $('#profile-delete').disabled=id()===1;
  $('#profile-toggle').textContent=tr(enabled?'Отключить':'Включить');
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
 openModal(tr('Копировать / переместить'),'<p>'+tr('Выбрано макросов: ')+macros.length+'</p>'+macroIdentityList(macros)+'<div class="form-row"><label for="transfer-mode">'+tr('Операция:')+'</label><select id="transfer-mode">'+modes+'</select></div><div class="form-row"><label for="transfer-profile">'+tr('В профиль:')+'</label><select id="transfer-profile"></select></div>',()=>{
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
    entry.key=key;if(key)plan.reserved.add(canonicalKey(key));resolveNext(index+1);
   }});
  }
  resolveNext(0);
 },{okText:tr('Продолжить')});
 const mode=$('#transfer-mode'),target=$('#transfer-profile');
 const updateTargets=()=>{
  const choices=transferTargets(macros,mode.value==='move'),previous=Number(target.value);
  $('#modal-ok').textContent=tr(mode.value==='move'?'Переместить':'Копировать');
  target.innerHTML=profileOptionMarkup(choices);
  if(choices.some(p=>p.id===previous))target.value=String(previous);
  else if(choices.some(p=>p.id===currentProfile()))target.value=String(currentProfile());
  else if(choices.length)target.value=String(choices[0].id);
 };
 mode.onchange=updateTargets;updateTargets();
}

// Share selection rendering for both lists. A table rebuild passes null,
// otherwise touch only the rows whose selected state actually changed.
function syncSelectedRows(rootId,attribute,ids,previousKey,accessible=false){
 const key=ids.join(',');
 if(key===previousKey)return key;
 const selected=new Set(ids),root=$('#'+rootId);
 const apply=(row,on)=>{
  if(!row)return;
  row.classList.toggle('selected',on);
  if(accessible)row.setAttribute('aria-selected',String(on));
 };
 const before=previousKey===null?null:new Set(previousKey?previousKey.split(',').map(Number):[]);
 if(before&&before.size+selected.size<=64){
  for(const id of before)if(!selected.has(id))apply($('#'+rootId+' tr[data-'+attribute+'="'+id+'"]'),false);
  for(const id of selected)if(!before.has(id))apply($('#'+rootId+' tr[data-'+attribute+'="'+id+'"]'),true);
 }else root.querySelectorAll('tr[data-'+attribute+']').forEach(row=>apply(row,selected.has(Number(row.dataset[attribute]))));
 return key;
}
function stepRowMarkup(g,number,child=false){
 const s=g.first,keyboard=['key_down','key_up'].includes(s.type);
 const detail=g.release?tr('Клавиша: ')+shortKeyLabel(s):compactSteps&&keyboard?tr(s.type==='key_down'?'Нажать клавишу':'Отпустить клавишу')+': '+shortKeyLabel(s):s.detail;
 const tip=g.release?s.detail+' — '+tr('Удержание: ')+g.release.delay+' '+tr('мс'):s.detail;
 return loc`<tr data-row="${s.n}" tabindex="0"${child?' class="repeat-child"':''}><td>${number}</td><td title="${esc(tip)}">${esc(detail)}</td><td>${s.delay} мс</td></tr>`;
}
function repeatRowMarkup(run){
 const g=run.group;
 if(!g.members)return stepRowMarkup(g,run.number);
 const s=g.first,expanded=repeatExpanded.has(run.key);
 const detail=g.members[0].release?tr('Клавиша: ')+shortKeyLabel(s):String(s.detail||'').replace(/(?:\s*—\s*|:\s*)X=-?\d+ Y=-?\d+$/,'');
 const label=tr(expanded?'Свернуть повторения':'Раскрыть повторения');
 const number=run.number+'–'+run.end;
 const toggle='<button type="button" class="repeat-toggle" data-repeat-toggle="'+s.n+'" aria-expanded="'+expanded+'" aria-label="'+esc(label)+'" title="'+esc(label)+'"'+(S.recording||S.playing?' disabled':'')+'>'+(expanded?'▾':'▸')+'</button>';
 const header='<tr class="repeat-summary'+(expanded?' repeat-open':'')+'"'+(expanded?'':' data-row="'+s.n+'" tabindex="0"')+'><td title="'+number+'">'+number+'</td><td title="'+esc(s.detail)+'"><div class="repeat-label">'+toggle+'<span class="repeat-name">'+esc(detail)+'</span><span class="repeat-count">×'+g.members.length+'</span></div></td><td title="'+esc(tr('Пауза перед первым шагом группы'))+'">'+s.delay+' '+tr('мс')+'</td></tr>';
 return header+(expanded?g.members.map((member,i)=>stepRowMarkup(member,run.number+i,true)).join(''):'');
}
function render(){
 const shown=visibleMacros();
 syncMacroSelection(shown);
 $('#macro-count').textContent=shown.length;
 const selectedCount=chosenMacros(shown).length;
 $('#macro-selected-count').textContent=selectedCount?' · '+tr('Выделено: ')+selectedCount:'';
 for(const column of ['name','key','count'])$('#macro-sort-'+column).setAttribute('aria-sort',macroSort.column===column?(macroSort.direction===1?'ascending':'descending'):'none');
 renderProfiles();
 const groups=stepGroups(),visibleSelection=selectedStepGroups(groups),blocks=visibleStepBlocks(groups),blockSelection=selectedStepBlocks(blocks);
 const tableKey=S.dataKey==null?null:S.dataKey+'|'+interfaceLanguage+'|'+currentProfile()+'|'+(S.showCommon!==false)+'|'+compactSteps+'|'+macroSort.column+'|'+macroSort.direction+'|'+repeatViewRevision+'|'+serviceRoles.map(role=>serviceKeys()[role]).join(',')+'|'+Boolean(S.recording||S.playing);
 if(tableKey===null||tableKey!==lastTableDataKey){
  const keys=scopedKeys();
  let lastOwner=0;
  const macroMarkup=shown.length?shown.map(m=>{
   const owner=macroProfile(m),controlConflict=isServiceHotkey(m.key),origin=macroOrigin(m,keys,controlConflict),inactive=!macroEnabled(m)||controlConflict||macroShadowed(m,keys);
   const heading=currentProfile()!==1&&S.showCommon!==false&&lastOwner!==owner?'<tr class="macro-section"><td colspan="3">'+esc(owner===1?tr('Общие макросы'):profileName(owner))+'</td></tr>':'';
   lastOwner=owner;
   return heading+'<tr data-id="'+m.id+'" tabindex="0" aria-selected="false" class="'+(inactive?'inactive-macro':'')+'"><td title="'+esc(m.name+(origin?' — '+origin:''))+'"><span class="macro-name">'+esc(m.name)+'</span>'+(origin?'<span class="macro-origin">'+esc(origin)+'</span>':'')+'</td><td title="'+esc(displayKey(m.key))+'">'+esc(displayKey(m.key))+'</td><td>'+(compactSteps?(m.compactCount??m.count):m.count)+'</td></tr>';
  }).join(''):'<tr class="placeholder"><td colspan="3">'+esc(tr('Макросов пока нет — ')+serviceKeyText('record')+tr(' для записи'))+'</td></tr>';
  if(macroMarkup!==lastMacroMarkup){$('#macro-list').innerHTML=macroMarkup;lastMacroMarkup=macroMarkup;lastMacroSelectionKey=null;}
  // Refresh row markup only when step contents change, not when selection changes.
  // Replacing <tr> after the first click prevents a normal browser dblclick.
  const stepMarkup=groups.length?repeatRuns(groups).map(repeatRowMarkup).join(''):'<tr class="placeholder"><td colspan="3">'+(selectedMacro()?tr('Шагов пока нет'):tr('Выбери макрос'))+'</td></tr>';
  if(stepMarkup!==lastStepMarkup){$('#step-list').innerHTML=stepMarkup;lastStepMarkup=stepMarkup;lastStepSelectionKey=null;}
  timing=estimateTiming(S.steps,selectedMacro()?.repeat||1);
  lastTableDataKey=tableKey;
 }
 lastMacroSelectionKey=syncSelectedRows('macro-list','id',macroSelection,lastMacroSelectionKey,true);
 const group=chosenMacros(shown),context=commandContext(shown,group,visibleSelection,blockSelection),single=group.length===1&&!pendingPrimary&&group[0].id===S.selected;
 $('#single-editor').hidden=!single;
 $('#group-editor').hidden=single;
 $('#group-title').textContent=group.length?tr('Выбрано макросов: ')+group.length:tr('Нет выбранных макросов');
 $('#group-description').textContent=pendingPrimary?tr('Загрузка макроса…'):group.length>1?tr('Выбери один макрос для редактирования шагов.'):shown.length?tr('Выбери макрос'):tr('Нет макросов в профиле');
 const summary=(group.length>1?group:[]).map(m=>'<div class="group-item"><span>'+esc(m.name)+'</span><span>'+esc(profileName(macroProfile(m)))+'</span><span>'+esc(displayKey(m.key))+'</span></div>').join('');
 if($('#group-list').innerHTML!==summary)$('#group-list').innerHTML=summary;
 const detail=single?group[0]:null;
 $('#macro-detail-name').textContent=detail?.name||'';
 $('#macro-detail-name').title=detail?.name||'';
 $('#macro-detail-key').textContent=detail?displayKey(detail.key):'';
 $('#macro-detail-profile').textContent=detail?tr('Профиль: ')+profileName(macroProfile(detail)):'';
 $('#macro-detail-profile').title=$('#macro-detail-profile').textContent;

 lastStepSelectionKey=syncSelectedRows('step-list','row',blockSelection.map(g=>g.first.n),lastStepSelectionKey);
 const macro=selectedMacro(),busy=S.recording||S.playing;
 $('#step-title').textContent=tr('Шаги макроса');
 $('#step-title').title=macro?macro.name:tr('Шаги макроса');
 const owner=$('#macro-owner');owner.hidden=!(macro&&macroProfile(macro)===1&&currentProfile()!==1);owner.textContent=owner.hidden?'':tr('Общий макрос — изменения для всех приложений');
 $('#step-counter').textContent=macro?tr('Шагов: ')+groups.length+(visibleSelection.length?' · '+tr('Выделено: ')+visibleSelection.length:''):'';
 const detailToggle=$('#step-detail-toggle');
 detailToggle.title=tr(compactSteps?'Показать отдельные шаги':'Объединить повторения и нажатия клавиш');
 detailToggle.setAttribute('aria-label',detailToggle.title);
 detailToggle.disabled=!!busy;
 detailToggle.setAttribute('aria-pressed',String(!compactSteps));
 $('#duration').textContent=macro?tr('Длительность: ')+(timing.obsolete?tr('Неизвестно — устаревшие шаги'):'≈ '+formatDuration(timing.ms)):'';
 $('#duration').title=tr('Не учитывает системные задержки.');
 if(document.activeElement!==$('#repeat')) $('#repeat').value=macro?macro.repeat:1;
 $('#repeat').disabled=!single||busy;
 $('#repeat').title=tr(!macro?'Выбери макрос.':busy?'Сначала заверши запись или воспроизведение.':'Повторы: 1–1000');
 renderRuntimeStatus();
 const reasons=new Map();
 document.querySelectorAll('[data-action]').forEach(b=>{
  const cmd=b.dataset.action;
  if(!reasons.has(cmd))reasons.set(cmd,unavailableReason(cmd,macro,context));
  const reason=reasons.get(cmd);
  b.disabled=!!reason;
  const allSelected=cmd==='selectAll'&&S.steps.length>0&&selection.length===S.steps.length;
  let label=actionHints[cmd]||'';
  if(cmd==='stop')label=tr(label)+' ('+serviceKeyText('stop')+')';
  if(cmd==='selectAll'){label=allSelected?'Снять выделение':label;b.setAttribute('aria-pressed',String(allSelected));}
  if(cmd==='toggleMacro'){
   const {enable}=context.togglePlan;
   label=group.length>1?(enable?'Включить выбранные':'Отключить выбранные'):(enable?'Включить макрос':'Отключить макрос');
   if(b.dataset.icon)b.dataset.state=enable?'disabled':'enabled';
   else b.textContent=tr(label);
  }
  if(cmd==='editStep'&&!b.dataset.icon)b.textContent=tr(label);
  if(cmd==='pauseMacros')label=S.paused?'Возобновить макросы':'Приостановить макросы';
  if(cmd==='selectMacros'){const all=group.length>1&&group.length===shown.length;label=all?'Оставить один':label;b.setAttribute('aria-pressed',String(all));}
  if(b.dataset.icon)b.setAttribute('aria-label',tr(label));
  b.title=tr(reason||label||'');
 });
 $('#side-status').textContent='v'+(S.version||'—')+' • '+(S.playing?serviceCaption('stop',' — остановить воспроизведение'):S.recording?serviceCaption('record',' — сохранить')+' • '+serviceCaption('cancel',' — отменить'):S.pendingPlayback?serviceCaption('stop',' — отмена запуска'):serviceCaption('record',' — запись'));
 refreshActivity();
}
function closeMenus(){$('#macro-context').hidden=true;$('#step-context').hidden=true}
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
 if(n&&!selectedStepBlocks().some(g=>g.first.n===n))chooseStep(n);
 showContext($('#step-context'),x,y);
}
function openModal(title,html,onOK,opt={}){if(keyPickerActive)closeModal();clearTimeout(modalFocusTimer);if(!$('#overlay').classList.contains('visible'))modalReturnFocus=document.activeElement;modalAction=onOK;$('#modal-title').textContent=title;$('#modal-content').innerHTML=html;$('#modal').classList.toggle('wide',!!opt.wide);$('#modal-ok').textContent=opt.okText||tr('Сохранить');$('#modal-ok').style.display=opt.noOK?'none':'';$('#modal-cancel').textContent=opt.cancelText||tr('Отмена');$('#overlay').classList.add('visible');if(host)call('modalState','on');modalFocusTimer=setTimeout(()=>{if($('#overlay').classList.contains('visible')&&!$('#modal-content').contains(document.activeElement))($('#modal-content').querySelector('input:not([type=hidden])')||$('#modal')).focus()},50)}
function closeModal(){clearTimeout(modalFocusTimer);modalFocusTimer=null;const wasOpen=$('#overlay').classList.contains('visible');if(keyCaptureListener){window.removeEventListener('keydown',keyCaptureListener,true);keyCaptureListener=null;}if(keyMouseCaptureListener){window.removeEventListener('mousedown',keyMouseCaptureListener,true);keyMouseCaptureListener=null;}if(keyMouseReleaseListener){window.removeEventListener('mouseup',keyMouseReleaseListener,true);window.removeEventListener('auxclick',keyMouseReleaseListener,true);keyMouseReleaseListener=null;}if(keyWheelCaptureListener){window.removeEventListener('wheel',keyWheelCaptureListener,true);keyWheelCaptureListener=null;}if(keyPickerActive){keyPickerActive=false;call('picker','off');}window.__applyCapturedMouseKey=null;modalAction=null;$('#overlay').classList.remove('visible');if(wasOpen&&host)call('modalState','off');if(wasOpen&&modalReturnFocus?.isConnected&&!modalReturnFocus.disabled)modalReturnFocus.focus();modalReturnFocus=null}
$('#close-modal').onclick=closeModal;$('#modal-cancel').onclick=closeModal;$('#modal-ok').onclick=e=>{if(e.detail<=1&&modalAction)modalAction()};
// Editor dialogs require explicit confirmation or cancellation. A drag from an input can produce a click on the overlay; never dismiss on the backdrop.
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'&&!e.ctrlKey&&!e.altKey&&!e.metaKey){
  const wasOpen=$('#overlay').classList.contains('visible')||!$('#macro-context').hidden||!$('#step-context').hidden;
  closeMenus();closeModal();
  if(!wasOpen&&!e.target.closest('input,textarea,select,[contenteditable]')){
   if(e.target.closest('.leftpanel'))changeMacroSelection([]);
   else if(selection.length)changeStepSelection([]);
  }
 }else if(!$('#overlay').classList.contains('visible')&&!e.ctrlKey&&!e.altKey&&!e.metaKey&&(e.key==='Enter'||e.key===' ')){
  const row=e.target.closest('tr[data-row],tr[data-id]');if(row&&!e.target.closest('button')){e.preventDefault();row.click()}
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
function isProtectedKey(combo,allowService=false){
 if(!combo||combo.includes('#'))return true;
 const b=combo.replace(/[\^!+]/g,'').toLowerCase();
 const ctrl=combo.includes('^'),alt=combo.includes('!'),shift=combo.includes('+');
 return (!allowService&&isServiceHotkey(combo))
  ||(ctrl&&alt&&b==='delete')
  ||(ctrl&&shift&&b==='esc')
  ||(alt&&['tab','f4','esc','space'].includes(b))
  ||(ctrl&&!alt&&!shift&&['d','z'].includes(b))
  ||(!ctrl&&!alt&&!shift&&['esc','tab','enter','backspace','delete','space','capslock','scrolllock','printscreen','appskey','pause'].includes(b))
  ||['lbutton','rbutton'].includes(b)
  ||(b.startsWith('wheel')&&!(ctrl||alt||shift))
  ||b.startsWith('browser_');
}
function validServiceKey(combo){
 const k=canonicalKey(combo);
 if(k==='^!esc')return true;
 return /^[\^!+]+(?:[a-z0-9]|f(?:[1-9]|1[0-9]|2[0-4]))$/.test(k)&&(k.includes('^')||k.includes('!'))&&!isProtectedKey(k,true);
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
// Public release does not transmit temporary picker traces.
function pickerTrace(stage,detail=''){}
// Suspend native capture on Alt+Tab, preserving the unconfirmed selection.
window.addEventListener('blur',()=>{if(keyPickerActive)call('picker','off')});
window.addEventListener('focus',()=>{
 if(keyPickerActive&&!document.hidden&&document.hasFocus()&&$('#overlay').classList.contains('visible')&&$('#key-preview'))call('picker','on');
});
function dismissHiddenPicker(){if(keyPickerActive)closeModal()}
window.addEventListener('pagehide',dismissHiddenPicker);
document.addEventListener('visibilitychange',()=>{if(document.hidden)dismissHiddenPicker()});
function keyModal(mode,transfer=null,recordProfileId=0){
 const cap=transfer?tr(transfer.move?'Переместить в профиль…':'Копировать в профиль…'):mode==='new'?tr('Горячая клавиша нового макроса'):tr('Сменить горячую клавишу');
 const profileId=transfer?transfer.profileId:mode==='new'?(recordProfileId||currentProfile()):macroProfile(selectedMacro());
 const skip=transfer?(transfer.move?transfer.macroId:0):mode==='rekey'?selectedMacro().id:0;
 let current=transfer?transfer.key:mode==='rekey'?(selectedMacro()?.key||''):'';
 let noKey=mode==='rekey'&&!current;
 const extra=mode==='new'&&profileId!==1?tr('Записываются только действия в одном окне выбранного приложения.'):'';
 const keyHint=v=>transfer?.taken?.has(canonicalKey(v))?tr('Конфликт с другим выбранным макросом.'):profileKeyHint(v,profileId,skip);
 const conflictText=transfer?.name?'<p><strong>'+esc(transfer.name)+'</strong> · '+tr('Конфликт клавиши: ')+esc(transfer.progress||'')+'</p><p>'+tr('Назначь другую клавишу для этого макроса.')+'</p>':'';
 openModal(cap,(mode==='rekey'?macroIdentityHeader(selectedMacro()):'')+conflictText+loc`<p>Профиль: <strong>${esc(profileName(profileId))}</strong></p><label>Нажми клавишу, сочетание или дополнительную кнопку мыши.</label><div class="key-preview" id="key-preview" tabindex="0">${esc(current?displayKey(current):noKey?tr('Без горячей клавиши'):tr('Выбери клавишу'))}</div><p class="hint">Enter — подтвердить · Esc — отменить</p><p class="hint">Одиночная буква заменяет обычный ввод в активном профиле. ${esc(extra)}</p><p id="profile-key-hint" class="hint">${esc(keyHint(current))}</p><button id="no-hotkey" type="button">Без горячей клавиши</button>`,()=>{
  pickerTrace('confirm','has_key='+Number(!!current));
  if(!current&&!noKey){pickerTrace('rejected','reason=empty');return toast(tr('Сначала нажми допустимую клавишу или кнопку.'));}
  if(current&&isProtectedKey(current))return toast(tr('Эта клавиша зарезервирована. Выбери другую.'));
  if(current&&(profileConflict(current,profileId,skip)||transfer?.taken?.has(canonicalKey(current)))){pickerTrace('rejected','reason=duplicate');return toast(keyHint(current)||tr('Клавиша уже занята в этом профиле.'));}
  closeModal();
  if(transfer?.onConfirm)transfer.onConfirm(current);
  else if(mode==='new')call('startRecording',current,profileId);
  else call(mode,current);
 },{okText:tr(!transfer&&mode==='new'?'Начать запись':'Подтвердить')});
 const setKey=v=>{if(!v||!$('#key-preview'))return;
  if(isProtectedKey(v)){pickerTrace('rejected','reason=protected combo='+v);return toast(tr('Эта клавиша зарезервирована. Выбери другую.'));}
  pickerTrace('accepted','combo='+v);
  noKey=false;current=v;$('#key-preview').textContent=displayKey(v);$('#profile-key-hint').textContent=keyHint(v);
 };
 $('#no-hotkey').onclick=()=>{noKey=true;current='';$('#key-preview').textContent=tr('Без горячей клавиши');$('#profile-key-hint').textContent='';$('#key-preview').focus();};
 function capture(e){if(!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
  if(!e.ctrlKey&&!e.altKey&&!e.metaKey&&(e.key==='Tab'||e.key==='Escape'))return;
  e.preventDefault();e.stopPropagation();
  if(e.isComposing||e.repeat)return;
  // Plain Enter confirms the selected hotkey, including from the numeric keypad.
  // Modified Enter remains available to the existing shortcut validation.
  if(e.key==='Enter'&&!e.ctrlKey&&!e.altKey&&!e.metaKey&&!e.shiftKey){
   $('#modal-ok').click();
   return;
  }
  const combo=keyName(e);
  if(!combo){
   if(!['Control','Alt','Shift','Meta','AltGraph'].includes(e.key))
    pickerTrace('dom_key','code='+String(e.code||'unknown')+' recognized=0 focus='+Number(document.hasFocus()));
   return;
  }
  setKey(combo);
 }
 function captureMouse(e){if(!document.hasFocus()||!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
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
 $('#key-preview').focus();
 keyPickerActive=true;
 if(!document.hidden)call('picker','on');
 pickerTrace('opened','focus='+Number(document.hasFocus())+' target='+Number(document.activeElement===$('#key-preview')));
}

function delayModal(){const selected=selectedStepGroups().map(g=>g.first);if(!selected.length){toast(tr('Выбери шаги.'));return;}const same=selected.every(s=>s.delay===selected[0].delay);openModal(selected.length===1?tr('Изменить паузу'):tr('Изменить паузы'),macroIdentityHeader(selectedMacro())+loc`<label for="delay-input">Пауза перед ${selected.length===1?tr('шагом №')+displayStepNumber(selected[0].n):selected.length+tr(' выбранными шагами')}</label><div class="inlineform"><input type="number" id="delay-input" min="0" max="600000" value="${same?selected[0].delay:''}" placeholder="${esc(same?tr('мс'):tr('Разные паузы'))}"> мс</div><div class="hint">1000 мс = 1 с.</div>${selected.length>1?'<p class="hint">'+tr('Новая пауза для всех выбранных шагов')+'</p>':''}`,()=>{const raw=$('#delay-input').value.trim();if(!/^\d+$/.test(raw))return toast(tr('Пауза: 0–600 000 мс.'));const val=Number(raw);if(!Number.isInteger(val)||val>600000)return toast(tr('Пауза: 0–600 000 мс.'));call('delay',val,selected.map(s=>s.n).join(','))},{okText:tr('Применить')})}
function keyboardStepModal(step,release=null){
 const vk=Number(step.vk).toString(16).toUpperCase().padStart(2,'0'),sc=Number(step.sc).toString(16).toUpperCase().padStart(3,'0');
 openModal(tr('Шаг №')+displayStepNumber(step.n),macroIdentityHeader(selectedMacro())+`<p>${esc(release?tr('Клавиша: ')+shortKeyLabel(step):step.detail||'')}</p><div class="inset">${tr('Коды клавиши (дополнительно)')}</div><p class="hint">${tr('VK — код клавиши, SC — код её физического положения.')}</p><div class="form-row"><label for="edit-vk">VK</label><input id="edit-vk" maxlength="2" value="${esc(vk)}"></div><div class="form-row"><label for="edit-sc">SC</label><input id="edit-sc" maxlength="3" value="${esc(sc)}"></div><div class="form-row">${release?`<label for="edit-hold">${tr('Удержание, мс:')}</label><input id="edit-hold" type="number" min="0" max="600000" step="1" value="${release.delay}">`:`<label for="edit-key-kind">${tr('Действие клавиатуры')}</label><select id="edit-key-kind"><option value="key_down" ${step.type==='key_down'?'selected':''}>${tr('Нажать клавишу')}</option><option value="key_up" ${step.type==='key_up'?'selected':''}>${tr('Отпустить клавишу')}</option></select>`}</div><div class="form-row"><label for="edit-delay">${tr('Пауза перед шагом, мс:')}</label><input id="edit-delay" type="number" min="0" max="600000" step="1" value="${step.delay}"></div>`,()=>{
  const v=$('#edit-vk').value.trim(),s=$('#edit-sc').value.trim(),d=$('#edit-delay').value.trim();
  if(!/^[0-9a-f]{1,2}$/i.test(v)||! /^[0-9a-f]{1,3}$/i.test(s)||parseInt(v,16)<8||parseInt(v,16)>254||parseInt(v,16)===231||parseInt(s,16)>511||!/^\d+$/.test(d)||Number(d)>600000)return toast(tr('Укажи допустимые коды VK/SC и паузу 0–600000 мс.'));
  if(release){
   const h=$('#edit-hold').value.trim();
   if(!/^\d+$/.test(h)||Number(h)>600000)return toast(tr('Удержание: 0–600 000 мс.'));
   call('editKey',step.n,v,s,'key_tap',d,h);
  }else call('editKey',step.n,v,s,$('#edit-key-kind').value,d);
 },{okText:tr('Применить')});
}
function clickModal(step){
 if(!step||!['click','wheel'].includes(step.type))return toast(tr('Выбери клик или прокрутку мыши.'));
 const buttons=[['LButton',tr('Левая кнопка')],['RButton',tr('Правая кнопка')],['MButton',tr('Средняя кнопка')],['WheelUp',tr('Колесо вверх')],['WheelDown',tr('Колесо вниз')]];
 openModal(tr('Шаг №')+displayStepNumber(step.n),macroIdentityHeader(selectedMacro())+loc`<div class="form-row"><label for="edit-x">X:</label><input id="edit-x" type="number" step="1" value="${step.x}"></div><div class="form-row"><label for="edit-y">Y:</label><input id="edit-y" type="number" step="1" value="${step.y}"></div><div class="form-row"><label for="edit-button">Действие мыши:</label><select id="edit-button">${buttons.map(([v,label])=>loc`<option value="${v}" ${step.button===v?'selected':''}>${label}</option>`).join('')}</select></div><div class="form-row"><label for="edit-delay">Пауза перед шагом, мс:</label><input id="edit-delay" type="number" min="0" max="600000" step="1" value="${step.delay}"></div>`,()=>{
   const x=$('#edit-x').value.trim(),y=$('#edit-y').value.trim(),d=$('#edit-delay').value.trim(),b=$('#edit-button').value;
   if(!/^-?\d+$/.test(x)||! /^-?\d+$/.test(y)||! /^\d+$/.test(d))return toast(tr('Координаты должны быть целыми числами, пауза — неотрицательной.'));
   if(![x,y].every(v=>Math.abs(Number(v))<=100000)||Number(d)>600000)return toast(tr('Координаты: -100000…100000; пауза: 0…600000 мс.'));
   call('editClick',step.n,x,y,b,d);
 },{okText:tr('Применить')});
}
function settingsModal(){
 const keyDraft=serviceRoles.map(role=>canonicalKey(serviceKeys()[role]));
 const initial=[S.startMinimized?'1':'0',S.profileNotifications!==false?'1':'0',S.autoRecordProfile!==false?'1':'0',interfaceLanguage,S.autoUpdate===true?'1':'0',...keyDraft];
 const values=()=>[$('#start-minimized').checked?'1':'0',$('#profile-notifications').checked?'1':'0',$('#auto-record-profile').checked?'1':'0',$('#interface-language').value,$('#auto-update').checked?'1':'0',...keyDraft];
 openModal(tr('Настройки программы'),loc`<div class="form-row"><label for="interface-language">Язык</label><select id="interface-language"><option value="ru" ${interfaceLanguage==='ru'?'selected':''}>Русский</option><option value="en" ${interfaceLanguage==='en'?'selected':''}>English</option></select></div><label class="setting-check"><input id="start-minimized" type="checkbox" ${S.startMinimized?'checked':''}> Запускать в трее</label><label class="setting-check"><input id="profile-notifications" type="checkbox" ${S.profileNotifications!==false?'checked':''}> Уведомлять об активации профиля</label><label class="setting-check"><input id="auto-record-profile" type="checkbox" ${S.autoRecordProfile!==false?'checked':''}> Автоматически выбирать профиль при записи</label><div class="settings-section"><strong>Горячие клавиши управления</strong><div class="control-key-row"><label for="control-record">Запись / сохранение</label><button type="button" id="control-record"></button></div><div class="control-key-row"><label for="control-cancel">Отмена записи</label><button type="button" id="control-cancel"></button></div><div class="control-key-row"><label for="control-stop">Остановка макроса</label><button type="button" id="control-stop"></button></div><p id="control-conflicts" class="hint" hidden></p><button id="control-defaults" type="button">По умолчанию</button></div><div class="settings-section"><p class="hint">Версия: <strong>${esc(S.version||'—')}</strong></p><label class="setting-check"><input id="auto-update" type="checkbox" ${S.autoUpdate===true?'checked':''}> Устанавливать обновления автоматически</label><p class="hint">При запуске программа может перезапуститься для установки новой версии.</p><button id="settings-update">Проверить обновления</button></div>`,()=>{if(new Set(keyDraft).size!==keyDraft.length)return toast(tr('Служебные сочетания должны различаться.'));call('setAppSettings',...values())});
 let capturing=-1;
 const buttons=serviceRoles.map(role=>$('#control-'+role));
 const refreshKeys=()=>{
  buttons.forEach((button,i)=>{button.textContent=i===capturing?tr('Нажми сочетание…'):serviceKeyLabel(keyDraft[i]);});
  const conflicts=S.macros.filter(m=>m.key&&keyDraft.includes(canonicalKey(m.key)));
  const hint=$('#control-conflicts');hint.hidden=!conflicts.length;
  hint.textContent=conflicts.length?tr('Совпадение с макросами: ')+conflicts.length+'. '+tr('Служебные сочетания имеют приоритет. Назначения макросов сохраняются.'):'';
 };
 buttons.forEach((button,i)=>{
  button.onclick=()=>{capturing=i;button.focus();refreshKeys()};
  button.onblur=()=>{if(capturing===i){capturing=-1;refreshKeys()}};
  button.onkeydown=e=>{
   if(capturing!==i)return;
   if(e.key==='Tab'){capturing=-1;refreshKeys();return;}
   e.preventDefault();e.stopPropagation();
   if(e.repeat||e.isComposing)return;
   if(e.key==='Escape'&&!e.ctrlKey&&!e.altKey&&!e.shiftKey&&!e.metaKey){capturing=-1;refreshKeys();return;}
   const combo=keyName(e);
   if(!combo)return;
   if(!validServiceKey(combo))return toast(tr('Используй Ctrl или Alt с буквой, цифрой или F1–F24.'));
   keyDraft[i]=canonicalKey(combo);capturing=-1;refreshKeys();
  };
 });
 $('#control-defaults').onclick=()=>{capturing=-1;serviceRoles.forEach((role,i)=>{keyDraft[i]=defaultServiceKeys[role]});refreshKeys()};
 refreshKeys();
 $('#settings-update').onclick=()=>{
  if(values().some((v,i)=>v!==initial[i]))return toast(tr('Сохрани или отмени изменения.'));
  action('checkUpdate');
 };
}
// A linked call may use Common or the owner's profile, never a foreign profile.
// Transitive dependencies are filtered up front; native persistence validates again.
function nestedCandidates(parentId,profileId,query=''){
 const index=new Map(S.macros.map(m=>[m.id,m]));
 function reaches(id,seen=new Set()){
  if(!parentId)return false;
  if(id===parentId)return true;
  if(seen.has(id))return false;
  seen.add(id);
  return (index.get(id)?.calls||[]).some(child=>reaches(child,seen));
 }
 const q=query.trim().toLocaleLowerCase();
 return S.macros.filter(m=>(macroProfile(m)===profileId||macroProfile(m)===1)&&
  macroEnabled(m)&&!reaches(m.id)&&(!q||m.name.toLocaleLowerCase().includes(q)||String(m.key||'').toLocaleLowerCase().includes(q)))
  .sort((a,b)=>(macroProfile(a)!==profileId)-(macroProfile(b)!==profileId)||macroCollator.compare(a.name,b.name)||a.id-b.id);
}
function nestedMacroModal(mode,step=null){
 const creating=mode==='create',editing=mode==='edit',parent=creating?null:selectedMacro();
 const owner=creating?currentProfile():macroProfile(parent);
 const after=selection.length?selection[selection.length-1]:0;
 const candidates=nestedCandidates(parent?.id||0,owner);
 const existing=editing?S.macros.find(m=>m.id===step.targetId):null;
 if(existing&&!candidates.some(m=>m.id===existing.id))candidates.push(existing);
 if(!candidates.length)return toast(tr('Нет доступных макросов.'));
 const title=tr(creating?'Создать составной макрос':editing?'Вызов макроса':'Вставить макрос');
 const nameField=creating?fld(tr('Название:'),'nested-name',tr('Составной макрос')):'';
 const settings=editing?'<div class="form-row"><label for="nested-repeat">'+tr('Повторы вызова:')+'</label><input id="nested-repeat" type="number" min="1" max="1000" value="'+step.callRepeat+'"></div><div class="form-row"><label for="nested-delay">'+tr('Пауза перед шагом, мс:')+'</label><input id="nested-delay" type="number" min="0" max="600000" value="'+step.delay+'"></div>':'';
 openModal(title,nameField+'<label for="nested-search">'+tr('Поиск макроса')+'</label><input id="nested-search" type="text" autocomplete="off" placeholder="'+esc(tr('Поиск макроса'))+'"><select id="nested-target" size="7" aria-label="'+esc(tr('Выбери вложенный макрос.'))+'"></select>'+settings,()=>{
  const id=Number($('#nested-target').value);
  if(!id||!candidates.some(m=>m.id===id))return toast(tr('Выбери вложенный макрос.'));
  if(creating){
   const name=$('#nested-name').value.trim();
   if(!name)return toast(tr('Название не может быть пустым'));
   return call('createComposite',owner,name,id);
  }
  if(editing){
   const count=Number($('#nested-repeat').value),delay=Number($('#nested-delay').value);
   if(!Number.isInteger(count)||count<1||count>1000||!Number.isInteger(delay)||delay<0||delay>600000)return toast(tr('Проверь значения.'));
   return call('editMacroCall',parent.id,step.n,id,count,delay);
  }
  call('insertMacro',parent.id,after,id,1,0);
 },{okText:tr(creating?'Создать':editing?'Сохранить':'Вставить')});
 const picker=$('#nested-target'),search=$('#nested-search');
 const refresh=()=>{
  const q=search.value.trim().toLocaleLowerCase(),previous=Number(picker.value)||existing?.id;
  const items=candidates.filter(m=>!q||m.name.toLocaleLowerCase().includes(q)||String(m.key||'').toLocaleLowerCase().includes(q));
  const groups=[owner,...(owner===1?[]:[1])];
  picker.innerHTML=groups.map(id=>{
   const options=items.filter(m=>macroProfile(m)===id).map(m=>'<option value="'+m.id+'">'+esc(m.name+' · '+displayKey(m.key)+(macroEnabled(m)?'':' · '+tr('Отключён')) )+'</option>').join('');
   return options?'<optgroup label="'+esc(profileName(id))+'">'+options+'</optgroup>':'';
  }).join('')||'<option disabled value="">'+tr('Нет совпадений')+'</option>';
  picker.value=String(items.some(m=>m.id===previous)?previous:items[0]?.id||'');
 };
 search.oninput=refresh;
 picker.ondblclick=()=>{if(!creating&&!editing&&picker.value)$('#modal-ok').click();};
 refresh();
}
function modalConfirm(title,text,fn){openModal(title,loc`<p style="line-height:1.5">${esc(text)}</p>`,()=>{fn();closeModal()},{okText:tr('Подтвердить')})}
function confirmMacroDeletion(items){
 if(!items.length)return;
 const ids=items.map(m=>m.id).join(',');
 const single=items.length===1;
 const title=tr(single?'Удалить макрос?':'Удалить выбранные макросы?');
 const count=single?'':'<p>'+esc(tr('Макросов к удалению: '))+items.length+'</p>';
 const list=macroIdentityList(items);
 const warning=items.some(m=>macroProfile(m)===1)?'<p class="hint">'+esc(tr('Общие макросы удаляются для всех приложений.'))+'</p>':'';
 openModal(title,count+list+warning,()=>call('batchMacro',ids,'delete'),{okText:tr('Удалить')});
}
function confirmStepDeletion(m){
 const groups=stepGroups(),chosen=new Set(selection),selected=groups.flatMap((g,i)=>chosen.has(g.first.n)||chosen.has(g.last.n)?[i+1]:[]);
 const ranges=[];
 for(const n of selected){const last=ranges[ranges.length-1];if(last&&last[1]===n-1)last[1]=n;else ranges.push([n,n]);}
 const numbers=ranges.map(([a,b])=>a===b?String(a):a+'–'+b).join(', ');
 const ids=selection.join(','),revision=S.dataKey,macroId=m.id;
 openModal(tr('Удалить выбранные шаги?'),macroIdentityHeader(m)+'<p>'+tr('Шагов к удалению: ')+selected.length+'</p><div class="delete-step-ranges" tabindex="0" aria-label="'+esc(tr('Выбранные шаги'))+'">'+esc(tr('Номера шагов: ')+numbers)+'</div><p class="hint">'+tr('Паузы сохраняются перед следующими шагами.')+'</p>',()=>{
  if(S.selected!==macroId||S.dataKey!==revision||selection.join(',')!==ids)return toast(tr('Выбор изменился. Открой подтверждение заново.'));
  call('deleteStep',macroId,ids);
 },{okText:tr('Удалить')});
}
function action(action,trigger=null){closeMenus();const busy=S.recording||S.playing;const m=selectedMacro();const reason=unavailableReason(action,m);if(reason)return toast(tr(reason),'warning');if(action==='stop')return call('stop');if(action==='help')action='about';
 if(action==='createComposite')return nestedMacroModal('create');
 if(action==='settings')return settingsModal();
 if(action==='manageProfiles')return manageProfilesModal();
 if(action==='pauseMacros')return call('pauseMacros');
 if(action==='transferProfile')return transferModal();
 if(action==='selectMacros'){
  const ids=visibleMacros().map(m=>m.id);
  return changeMacroSelection(macroSelection.length>1&&macroSelection.length===ids.length?[S.selected]:ids);
 }
 if(action==='toggleMacro'){
  const plan=macroTogglePlan(chosenMacros());
  if(plan.blocked)return toast(tr('Сначала включи профиль.'));
  if(plan.targets.length)return call('batchMacro',plan.targets.map(m=>m.id).join(','),plan.enable?'enable':'disable');
 }
 if(action==='deleteMacro')return confirmMacroDeletion(chosenMacros());
 if(action==='about'){
  openModal(tr('Справка'),loc`<p><strong>${esc(serviceKeyText('record'))}</strong> — запись и сохранение</p><p><strong>${esc(serviceKeyText('cancel'))}</strong> — отмена записи</p><p><strong>${esc(serviceKeyText('stop'))}</strong> — остановка макроса</p><p>Запуск — назначенной клавишей.</p><p>Записываются клики, прокрутка и клавиатура. Не вводи пароли во время записи.</p><p class="hint">Версия: <strong>${esc(S.version||'—')}</strong></p>`,null,{noOK:true,cancelText:tr('Закрыть')});
  return;
 }
 if(action==='checkUpdate'){if(busy)return toast(tr('Сначала заверши запись или воспроизведение.'));openModal(tr('Проверка обновлений'),tr('<p>Проверка обновлений…</p>'),null,{noOK:true});return call('checkUpdate');}
 if(action==='exit')return modalConfirm(tr('Выход'),tr('Завершить программу? Во время записи лучше сначала сохранить её сочетанием ')+serviceKeyText('record')+'.',()=>call('exit'));
 if(action==='undoStep'){if(busy)return toast(tr('Сначала заверши запись или воспроизведение.'));return call('undoStep');}
 if(!m)return toast(tr('Выбери макрос'));if(busy)return toast(tr('Сначала заверши запись или воспроизведение.'));
 if(action==='rename')return openModal(tr('Переименовать макрос'),macroIdentityHeader(m)+fld(tr('Название:'),'name',m.name),()=>{let v=$('#name').value.trim();if(!v)return toast(tr('Название не может быть пустым'));call('rename',v)});
 if(action==='macroSettings')return openModal(tr('Настройки макроса'),macroIdentityHeader(m)+loc`<label class="setting-check"><input id="macro-use-layout" type="checkbox" ${m.useLayout?'checked':''}> Сохранять раскладку при воспроизведении</label><p class="hint">При воспроизведении используются раскладки, сохранённые при записи. Например, латинские буквы останутся латинскими при активной русской раскладке. Для старых шагов без данных используется текущая раскладка.</p>`,()=>call('macroLayout',$('#macro-use-layout').checked?'1':'0'));
 if(action==='rekey')return keyModal('rekey');
 if(action==='addClicks')return call('recordExtra');
 if(action==='insertMacro')return nestedMacroModal('insert');
 if(action==='openNested')return call('openNested',m.id,selectedStepGroups()[0].first.n);
 if(action==='editStep'){
  const selected=selectedStepGroups();
  if(selected.length>1)return delayModal();
  const g=selected[0],st=g?.first;
  if(!st)return toast(tr('Шаг не найден.'));
  return st.type==='macro_call'?nestedMacroModal('edit',st):['key_down','key_up'].includes(st.type)?keyboardStepModal(st,g.release):clickModal(st);
 }
 if(action==='duplicateStep'){if(!selection.length)return toast(tr('Выбери шаги.'));return call('duplicateStep');}
 if(action==='selectAll')return changeStepSelection(selection.length===S.steps.length?[]:S.steps.map(s=>s.n))
 if(action==='moveUp'||action==='moveDown'){
  const groups=visibleStepBlocks(),selected=selectedStepBlocks(groups);
  if(selected.length!==1)return toast(tr('Выбери один шаг.'));
  const i=groups.findIndex(g=>g.first.n===selected[0].first.n),neighbor=groups[i+(action==='moveUp'?-1:1)];
  if(neighbor)return call(action,groupIds(neighbor).length,groupIds(selected[0]).length);
  return;
 }
 if(action==='deleteStep'){
  if(!selection.length)return toast(tr('Выбери шаги.'));
  if(selection.length===S.steps.length)return toast(tr('Чтобы удалить все шаги, удали макрос.'));
  if(selectedStepGroups().length>1)return confirmStepDeletion(m);
  return call('deleteStep');
 }
}
document.addEventListener('click',e=>{const repeat=e.target.closest('[data-repeat-toggle]');if(repeat){closeMenus();toggleRepeat(Number(repeat.dataset.repeatToggle));return}const sort=e.target.closest('[data-macro-sort]');if(sort){closeMenus();toggleMacroSort(sort.dataset.macroSort);return}const row=e.target.closest('tr[data-id]');if(row){closeMenus();chooseMacro(Number(row.dataset.id),e.ctrlKey,e.shiftKey);return}const step=e.target.closest('[data-row]');if(step){closeMenus();chooseStep(Number(step.dataset.row),e.ctrlKey,e.shiftKey);return}const actionBtn=e.target.closest('[data-action]');if(actionBtn&&!actionBtn.disabled){if(e.detail<=1||['moveUp','moveDown'].includes(actionBtn.dataset.action))action(actionBtn.dataset.action,actionBtn);return}if(!e.target.closest('#macro-context,#step-context'))closeMenus()});
$('#update-available').addEventListener('click',()=>{
 if(S.updateAvailable&&!S.recording&&!S.playing&&!S.updating&&!S.checkingUpdate&&!$('#overlay').classList.contains('visible'))action('checkUpdate');
});
$('#step-detail-toggle').addEventListener('click',()=>{
 if(S.recording||S.playing)return;
 compactSteps=!compactSteps;repeatExpanded.clear();repeatViewRevision++;
 call('stepView',compactSteps?'compact':'detailed');
 changeStepSelection(selection);
 render();
});
$('#repeat').addEventListener('change',()=>{const v=Number($('#repeat').value);if(!Number.isInteger(v)||v<1||v>1000){toast(tr('Повторы: от 1 до 1000'),'warning');$('#repeat').value=selectedMacro()?.repeat||1;return}if(v!==selectedMacro()?.repeat)call('repeat',v)});
$('#step-list').addEventListener('dblclick',e=>{const row=e.target.closest('[data-row]');if(!row||e.target.closest('[data-repeat-toggle]')||S.recording||S.playing||pendingPrimary)return;const n=Number(row.dataset.row);chooseStep(n);action('editStep')});
$('#profile-select').addEventListener('change',()=>{const id=Number($('#profile-select').value);if(host)call('selectProfile',id);else{S.selectedProfile=id;render()}});
// Full snapshots and small state-only updates share the existing message type.
function acceptWebState(d){
 const full=['profiles','macros','steps'].every(k=>Array.isArray(d[k]));
 if(!full&&(!d.dataKey||d.dataKey!==S.dataKey||!['profiles','macros','steps'].every(k=>Array.isArray(S[k])))){
  call('ready');return false;
 }
 const old=S.selected;
 S=full?d:{...d,profiles:S.profiles,macros:S.macros,steps:S.steps};
 applyInterfaceLanguage(S.language);
 const normalized=normalizeStepSelection(S.rows),normalizedKey=normalized.join(',');
 if(old!==S.selected||selection.join(',')!==normalizedKey){
  selection=normalized;
  anchor=selection.length?selection[selection.length-1]:0;
 }
 if(S.rows.join(',')!==normalizedKey)call('selectSteps',normalizedKey);
 render();
 return true;
}
if(host){
 window.chrome.webview.addEventListener('message',e=>{
  const d=e.data;
  if(!d)return;
  if(d.type==='state')acceptWebState(d);
  else if(d.type==='activity'){activityState=d;refreshActivity()}
  else if(d.type==='toast')toast(d.text,d.kind||'info');
  else if(d.type==='trayCheckUpdate'){if(!$('#overlay').classList.contains('visible'))action('checkUpdate')}
  else if(d.type==='updateCheck'){
   if(d.status==='available')openModal(tr('Доступно обновление'),loc`<p>Текущая версия: <strong>${esc(d.installed)}</strong></p><p>Новая версия: <strong>${esc(d.version)}</strong></p><p>Программа перезапустится после обновления. Макросы сохранятся.</p>`,()=>{call('applyUpdate');closeModal()},{okText:tr('Установить обновление')});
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
   keyModal(mode,null,Number(d.profileId)||0);
  }
  else if(d.type==='capturedHotkey'){if(keyPickerActive&&document.hasFocus()&&window.__applyCapturedMouseKey)window.__applyCapturedMouseKey(d.key)}
 });
 call('ready');
}
render();
