'use strict';
const $ = (s) => document.querySelector(s);
let S = {macros:[],selected:0,steps:[],rows:[],recording:false,playing:false,status:'Готово',version:'—'};
let selection = [], anchor = 0, modalAction = null, previewPath = '', previewData = '', keyCaptureListener = null, keyMouseCaptureListener = null, keyMouseReleaseListener = null, keyWheelCaptureListener = null, keyPickerActive=false;
let lastMacroMarkup = null;
let lastStepMarkup = null; // Preserve row DOM between clicks so dblclick can fire.
const host = !!(window.chrome && window.chrome.webview && window.chrome.webview.hostObjects);
function call(cmd,...args){if(!host){toast('Демонстрационный режим HTML: открой через AHK.');return;}try{window.chrome.webview.hostObjects.sync.Action(cmd,...args.map(x=>String(x??'')));}catch(e){toast('Ошибка связи с AHK: '+e.message);}}
function toast(txt){const t=$('#toast');t.textContent=txt;t.style.display='block';clearTimeout(toast.timer);toast.timer=setTimeout(()=>t.style.display='none',4000)}
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
function selectedMacro(){return S.macros.find(m=>m.id===S.selected)}
function displayKey(k){const raw=String(k||'');const names={'^':'Ctrl','!':'Alt','+':'Shift','#':'Win'};let i=0,parts=[];while(i<raw.length&&names[raw[i]])parts.push(names[raw[i++]]);return [...parts,raw.slice(i)].filter(Boolean).join(' + ')}
function render(){
 $('#macro-count').textContent=S.macros.length;
 const macroMarkup=S.macros.length?S.macros.map(m=>`<tr data-id="${m.id}" tabindex="0"><td>${esc(m.name)}</td><td>${esc(displayKey(m.key))}</td><td>${m.count}</td></tr>`).join(''):'<tr class="placeholder"><td colspan="3">Макросов пока нет — нажми «Записать»</td></tr>';
 if(macroMarkup!==lastMacroMarkup){$('#macro-list').innerHTML=macroMarkup;lastMacroMarkup=macroMarkup;}
 $('#macro-list').querySelectorAll('tr[data-id]').forEach(row=>row.classList.toggle('selected',Number(row.dataset.id)===S.selected));
 // Refresh row markup only when step contents change, not when selection changes.
 // Replacing <tr> after the first click prevents a normal browser dblclick.
 const stepMarkup=S.steps.length?S.steps.map(s=>`<tr data-row="${s.n}" tabindex="0"><td>${s.n}</td><td title="${esc(s.detail)}">${esc(s.detail)}</td><td>${s.delay} мс</td></tr>`).join(''):'<tr class="placeholder"><td colspan="3">'+(selectedMacro()?'Шагов пока нет':'Выбери макрос слева')+'</td></tr>';
 if(stepMarkup!==lastStepMarkup){$('#step-list').innerHTML=stepMarkup;lastStepMarkup=stepMarkup;}
 $('#step-list').querySelectorAll('tr[data-row]').forEach(row=>row.classList.toggle('selected',selection.includes(Number(row.dataset.row))));
 const macro=selectedMacro(),busy=S.recording||S.playing;
 $('#step-title').textContent='Шаги макроса: '+(macro?macro.name:'—');
 $('#step-counter').textContent=macro?'Шагов: '+S.steps.length+' · Повторов: '+macro.repeat:'';
 if(document.activeElement!==$('#repeat')) $('#repeat').value=macro?macro.repeat:1;
 $('#repeat').disabled=!macro||busy;
 $('#lamp').className='state-lamp'+(S.recording?' recording':S.playing?' playing':'');
 $('#status').textContent=S.status||'Готово — F9 для аварийной остановки';
 $('#record').innerHTML=S.recording?'<span class="dot">●</span> Сохранить запись':'<span class="dot">●</span> Записать';
 $('#record').dataset.action=S.recording?'finish':'new';
 $('#record').disabled=S.playing;
 $('#record-cancel').hidden=!S.recording;
 $('#record-cancel').disabled=!S.recording;
 $('#play').disabled=!macro||busy;
 ['rename','rekey','copy','delete'].forEach(id=>$('#'+id).disabled=!macro||busy);
 document.querySelectorAll('[data-action]').forEach(b=>{
  if(!b.id && !['new','help','about','checkUpdate','exit','finish','cancelRecord','play','rename','rekey','copy','deleteMacro'].includes(b.dataset.action)) b.disabled=!macro||busy;
 });
 $('#side-status').textContent='v'+(S.version||'—')+' • '+(S.playing?'F9 — остановить воспроизведение':S.recording?'Ctrl+Alt+R — сохранить • Ctrl+Alt+Esc — отменить':'Ctrl+Alt+R — запись • F9 — стоп');
}
function closeMenus(){document.querySelectorAll('.menu-wrap.open').forEach(x=>x.classList.remove('open'))}
function openModal(title,html,onOK,opt={}){modalAction=onOK;previewPath='';previewData='';$('#modal-title').textContent=title;$('#modal-content').innerHTML=html;$('#modal').classList.toggle('wide',!!opt.wide);$('#modal-ok').textContent=opt.okText||'Сохранить';$('#modal-ok').style.display=opt.noOK?'none':'';$('#modal-cancel').textContent=opt.cancelText||'Отмена';$('#overlay').classList.add('visible');setTimeout(()=>$('#modal-content').querySelector('input:not([type=hidden])')?.focus(),50)}
function closeModal(){if(keyCaptureListener){window.removeEventListener('keydown',keyCaptureListener,true);keyCaptureListener=null;}if(keyMouseCaptureListener){window.removeEventListener('mousedown',keyMouseCaptureListener,true);keyMouseCaptureListener=null;}if(keyMouseReleaseListener){window.removeEventListener('mouseup',keyMouseReleaseListener,true);window.removeEventListener('auxclick',keyMouseReleaseListener,true);keyMouseReleaseListener=null;}if(keyWheelCaptureListener){window.removeEventListener('wheel',keyWheelCaptureListener,true);keyWheelCaptureListener=null;}if(keyPickerActive){keyPickerActive=false;call('picker','off');}window.__applyCapturedMouseKey=null;modalAction=null;$('#overlay').classList.remove('visible')}
$('#close-modal').onclick=closeModal;$('#modal-cancel').onclick=closeModal;$('#modal-ok').onclick=()=>{if(modalAction)modalAction()};
$('#overlay').addEventListener('click',e=>{if(e.target===$('#overlay'))closeModal()});
document.addEventListener('keydown',e=>{if(e.key==='Escape'){closeMenus();closeModal()}});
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
const fld=(label,id,value='',hint='')=>`<div class="form-row"><label for="${id}">${label}</label><input id="${id}" type="text" value="${esc(value)}">${hint?`<div class="hint">${esc(hint)}</div>`:''}</div>`;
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
 const cap=mode==='new'?'Горячая клавиша нового макроса':mode==='copy'?'Клавиша для копии':'Сменить горячую клавишу';
 let current=mode==='rekey'?(selectedMacro()?.key||''):'';
 openModal(cap,`<label>Нажми клавишу, сочетание или боковую кнопку мыши:</label><div class="key-preview" id="key-preview">${esc(current?displayKey(current):'Нажми клавиши или боковую кнопку')}</div><div class="hint">Поддерживаются F1–F24, буквы, цифры, NumPad, клавиши навигации, XButton1/XButton2 и средняя кнопка мыши, в том числе с Ctrl/Alt/Shift. Win и системные сочетания запрещены; F9 и Ctrl+Alt+R/Esc зарезервированы. Одиночная буква перехватывается во всех приложениях.</div>`,()=>{
  if(!current)return toast('Сначала нажми допустимую клавишу или кнопку.');
  if(isProtectedKey(current))return toast('Эта клавиша зарезервирована. Выбери другую.');
  closeModal();call(mode==='new'?'startRecording':mode,current);
 },{okText:'Подтвердить'});
 const setKey=v=>{if(!v||!$('#key-preview'))return;
  if(isProtectedKey(v))return toast('Системная или служебная клавиша: выбери другую.');
  current=v;$('#key-preview').textContent=displayKey(v);
 };
 function capture(e){if(!$('#overlay').classList.contains('visible')||!$('#key-preview'))return;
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

function delayModal(){const selected=S.steps.filter(s=>selection.includes(s.n));if(!selected.length){toast('Сначала выдели один или несколько шагов.');return;}const same=selected.every(s=>s.delay===selected[0].delay);openModal(selected.length===1?'Изменить паузу':'Массовое изменение пауз',`<label>Пауза ПЕРЕД ${selected.length===1?'шагом №'+selected[0].n:selected.length+' выбранными шагами'}</label><div class="inlineform"><input type="number" id="delay-input" min="0" max="600000" value="${same?selected[0].delay:''}" placeholder="мс"> мс</div><div class="inset">1000 мс = 1 секунда. Изменение применяется ко всем выделенным шагам.</div>`,()=>{const raw=$('#delay-input').value.trim();if(!/^\d+$/.test(raw))return toast('Введи задержку от 0 до 600000 мс');const val=Number(raw);if(!Number.isInteger(val)||val>600000)return toast('Нужна задержка от 0 до 600000 мс');call('delay',val);closeModal()},{okText:'Применить'})}
function clickModal(step){
 if(!step||!['click','wheel'].includes(step.type))return toast('Выбери клик или прокрутку мыши.');
 const buttons=[['LButton','Левая кнопка'],['RButton','Правая кнопка'],['MButton','Средняя кнопка'],['WheelUp','Колесо вверх'],['WheelDown','Колесо вниз']];
 openModal('Редактирование шага №'+step.n,`<div class="form-row"><label for="edit-x">Координата X:</label><input id="edit-x" type="number" step="1" value="${step.x}"></div><div class="form-row"><label for="edit-y">Координата Y:</label><input id="edit-y" type="number" step="1" value="${step.y}"></div><div class="form-row"><label for="edit-button">Действие мыши:</label><select id="edit-button">${buttons.map(([v,label])=>`<option value="${v}" ${step.button===v?'selected':''}>${label}</option>`).join('')}</select></div><div class="form-row"><label for="edit-delay">Пауза ПЕРЕД шагом, мс:</label><input id="edit-delay" type="number" min="0" max="600000" step="1" value="${step.delay}"></div><div class="inset">Здесь меняются направление прокрутки или кнопка, координаты и пауза одного шага. Для нескольких пауз используй «Изменить паузы».</div>`,()=>{
   const x=$('#edit-x').value.trim(),y=$('#edit-y').value.trim(),d=$('#edit-delay').value.trim(),b=$('#edit-button').value;
   if(!/^-?\d+$/.test(x)||! /^-?\d+$/.test(y)||! /^\d+$/.test(d))return toast('Координаты должны быть целыми числами, пауза — неотрицательной.');
   if(![x,y].every(v=>Math.abs(Number(v))<=100000)||Number(d)>600000)return toast('Координаты: -100000…100000; пауза: 0…600000 мс.');
   call('editClick',step.n,x,y,b,d);
 },{okText:'Применить'});
}
function imageModal(kind, original=null){if(kind!=='wait_image')return toast('Клик по изображению удалён. Удали старый шаг и запиши обычный клик.');let editing=!!original, path=original?.image||'',timeout=original?.timeout??10000,variation=original?.variation??0,button='LButton',delay=original?.delay??0;const title='Ожидание изображения';
 openModal(editing?'Настроить: '+title:title,`<div class="form-row"><label>Файл изображения:</label><div class="fileline"><input type="text" id="img-path" placeholder="PNG, BMP или JPG" value="${esc(path)}"><button id="browse" type="button">Обзор...</button></div><div class="image-preview" id="image-preview"><span class="fallback">Предпросмотр образца</span></div><div class="image-check"><button id="img-test" type="button">⌕ Проверить изображение</button><span>Окно временно скроется. Клик не выполняется.</span></div></div><div class="form-row"><label>Максимальное ожидание:</label><div class="inlineform"><input id="img-timeout" type="number" min="0" max="60000" value="${timeout}"> мс</div><div class="hint">0 — однократная проверка, максимум 60 000 мс</div></div><div class="form-row"><label>Допуск цвета (0–255):</label><div class="inlineform"><input id="img-variation" type="number" min="0" max="255" value="${variation}"> / 255</div></div>${kind==='image_click'?`<div class="form-row"><label>Кнопка мыши:</label><select id="img-button"><option value="LButton" ${button==='LButton'?'selected':''}>Левая</option><option value="RButton" ${button==='RButton'?'selected':''}>Правая</option><option value="MButton" ${button==='MButton'?'selected':''}>Средняя</option></select></div>`:''}<div class="form-row"><label>Пауза перед шагом:</label><div class="inlineform"><input id="img-delay" type="number" min="0" max="600000" value="${delay}"> мс</div></div><div class="inset">${kind==='image_click'?'Если изображение не найдено, клик будет пропущен.':'Если изображение не появится за отведённое время, макрос остановится.'}</div>`,()=>{
  const p=$('#img-path').value.trim(),tRaw=$('#img-timeout').value.trim(),vRaw=$('#img-variation').value.trim(),dRaw=$('#img-delay').value.trim();
  if(![tRaw,vRaw,dRaw].every(x=>/^\d+$/.test(x)))return toast('Все числовые поля должны быть заполнены целыми числами');
  const t=Number(tRaw),v=Number(vRaw),d=Number(dRaw);if(!p)return toast('Выбери файл изображения');if(![t,v,d].every(Number.isInteger)||t<0||t>60000||v<0||v>255||d<0||d>600000)return toast('Проверь числовые значения');call('imageSave',kind,p,t,v,$('#img-button')?.value||'LButton',d,original?.n||0);
 },{wide:true,okText:'Сохранить'});
 $('#browse').onclick=()=>call('browseImage');$('#img-test').onclick=()=>call('testImage',$('#img-path').value.trim(),$('#img-variation').value);if(path)call('previewImage',path);
}
function modalConfirm(title,text,fn){openModal(title,`<p style="line-height:1.5">${esc(text)}</p>`,()=>{fn();closeModal()},{okText:'Подтвердить'})}
function action(action){closeMenus();const busy=S.recording||S.playing;const m=selectedMacro();if(action==='new'){if(busy)return toast('Сначала заверши текущую запись или воспроизведение.');return keyModal('new');}if(action==='finish')return call('finishRecording');if(action==='cancelRecord')return call('cancelRecording');if(action==='stop')return call('stop');if(action==='help')return call('help');
 if(action==='about')return openModal('О программе',`<p><strong>MouseMacro Manager</strong></p><p>Версия: <strong>${esc(S.version||'—')}</strong></p><p>Локальная программа на AutoHotkey v2 + WebView2.</p><p>Обновления загружаются из репозитория Gh0StCK/MouseMacro-Manager на GitHub. Макросы и изображения не заменяются.</p>`,null,{noOK:true,cancelText:'Закрыть'});
 if(action==='checkUpdate'){if(busy)return toast('Сначала заверши запись или воспроизведение.');openModal('Проверка обновлений','<p>Проверяю доступные версии на GitHub…</p>',null,{noOK:true});return call('checkUpdate');}
 if(action==='exit')return modalConfirm('Выход','Завершить программу? Во время записи лучше сначала сохранить её сочетанием Ctrl+Alt+R.',()=>call('exit'));
 if(action==='undoStep'){if(busy)return toast('Сначала закончи запись или воспроизведение.');return call('undoStep');}
 if(!m)return toast('Выбери макрос слева');if(busy)return toast('Сначала закончи запись или воспроизведение.');
 if(action==='play')return call('play');if(action==='rename')return openModal('Переименовать макрос',fld('Название:','name',m.name),()=>{let v=$('#name').value.trim();if(!v)return toast('Название не может быть пустым');call('rename',v);closeModal()});
 if(action==='rekey')return keyModal('rekey');if(action==='copy')return keyModal('copy');if(action==='deleteMacro')return modalConfirm('Удалить макрос?','Будет удалён «'+m.name+'» вместе со всеми '+m.count+' шагами.',()=>call('deleteMacro'));
 if(action==='addClicks')return call('recordExtra');if(action==='wait_image'){if(selection.length>1)return toast('Для вставки выбери один шаг или сними выделение.');return imageModal(action)}
 if(action==='editStep'){if(selection.length!==1)return toast('Выбери один шаг.');const st=S.steps.find(s=>s.n===selection[0]);if(!st)return toast('Шаг не найден.');if(st.type==='click'||st.type==='wheel')return clickModal(st);if(st.type==='wait_image')return imageModal('wait_image',st);return toast('Клик по изображению удалён. Удали этот устаревший шаг или запиши обычный клик.');}
 if(action==='duplicateStep'){if(!selection.length)return toast('Сначала выдели один или несколько шагов');return call('duplicateStep');}
 if(action==='delay')return delayModal();if(action==='selectAll'){selection=S.steps.map(s=>s.n);call('selectSteps',selection.join(','));return render()}
 if(action==='moveUp'||action==='moveDown'){if(selection.length!==1)return toast('Для перемещения выбери один шаг');return call(action)}
 if(action==='deleteStep'){if(!selection.length)return toast('Сначала выдели шаги для удаления');if(selection.length===S.steps.length)return toast('Нельзя удалить все шаги: удали макрос целиком');if(selection.length>1)return modalConfirm('Удалить выбранные шаги?','Будут удалены '+selection.length+' шагов. Паузы удалённых шагов перейдут к следующим оставшимся шагам.',()=>call('deleteStep'));return call('deleteStep')}
}
document.addEventListener('click',e=>{const menuBtn=e.target.closest('[data-menu]');if(menuBtn){const owner=menuBtn.closest('.menu-wrap');const was=owner.classList.contains('open');closeMenus();owner.classList.toggle('open',!was);return}const row=e.target.closest('[data-id]');if(row){selection=[];anchor=0;call('selectMacro',row.dataset.id);return}const step=e.target.closest('[data-row]');if(step){const n=Number(step.dataset.row);if(e.shiftKey&&anchor){const low=Math.min(anchor,n),high=Math.max(anchor,n);selection=S.steps.filter(s=>s.n>=low&&s.n<=high).map(s=>s.n)}else if(e.ctrlKey){selection=selection.includes(n)?selection.filter(x=>x!==n):[...selection,n];anchor=n}else{selection=[n];anchor=n}call('selectSteps',selection.join(','));render();return}const actionBtn=e.target.closest('[data-action]');if(actionBtn&&!actionBtn.disabled){action(actionBtn.dataset.action);return}if(!e.target.closest('.menu-wrap'))closeMenus()});
$('#repeat').addEventListener('change',()=>{const v=Number($('#repeat').value);if(!Number.isInteger(v)||v<1||v>1000){toast('Повторы: от 1 до 1000');render();return}call('repeat',v)});
$('#step-list').addEventListener('dblclick',e=>{const row=e.target.closest('[data-row]');if(!row)return;const n=Number(row.dataset.row);selection=[n];anchor=n;call('selectSteps',String(n));render();delayModal()});
if(host){window.chrome.webview.addEventListener('message',e=>{const d=e.data;if(!d)return;if(d.type==='state'){const old=S.selected;S=d;if(old!==S.selected||JSON.stringify(selection)!==JSON.stringify(S.rows)){selection=S.rows.slice();anchor=selection.length?selection[selection.length-1]:0}render()}else if(d.type==='toast')toast(d.text);else if(d.type==='updateCheck'){if(d.status==='available')openModal('Доступно обновление',`<p>Текущая версия: <strong>${esc(d.installed)}</strong></p><p>Новая версия: <strong>${esc(d.version)}</strong></p><p>После подтверждения программа закроется, обновлятор заменит программные файлы и запустит её снова. Пользовательские макросы и изображения сохранятся.</p>`,()=>{call('applyUpdate');closeModal()},{okText:'Установить обновление'});else if(d.status==='latest')openModal('Обновлений нет',`<p>Установлена актуальная версия <strong>${esc(d.installed)}</strong>.</p>`,null,{noOK:true});else openModal('Не удалось проверить обновления',`<p>${esc(d.message||'Проверь подключение к интернету и попробуй ещё раз.')}</p>`,null,{noOK:true});}else if(d.type==='closeModal')closeModal();else if(d.type==='openHotkeyPicker'){
 const mode=String(d.mode||'');
 if(!['new','copy','rekey'].includes(mode))return;
 if(S.recording||S.playing||keyPickerActive||$('#overlay').classList.contains('visible')){
  toast('Сначала заверши текущую операцию и закрой открытое окно.');
  return;
 }
 keyModal(mode);
}else if(d.type==='capturedHotkey'){if(keyPickerActive&&window.__applyCapturedMouseKey)window.__applyCapturedMouseKey(d.key)}else if(d.type==='imagePicked'){previewPath=d.path;previewData=d.preview;if($('#img-path'))$('#img-path').value=previewPath;if($('#image-preview'))$('#image-preview').innerHTML=previewData?`<img src="${esc(previewData)}" alt="Образец">`:'<span class="fallback">Изображение выбрано</span>'}});call('ready')}
render();
