import {node, preview, samples} from "./preview.js";

const $ = id => document.getElementById(id);
const system = matchMedia("(prefers-color-scheme: dark)");
const title = s => s[0].toUpperCase() + s.slice(1);
const indexes = new Map();
let data, state, personal = null, selection = 3, side = "b", timer;

function notify(text) {
  clearTimeout(timer);
  $("message").textContent = text;
  timer = setTimeout(() => $("message").textContent = "", 2400);
}
async function copy(value) {
  try { await navigator.clipboard.writeText(value); notify("Copied"); }
  catch { window.prompt("Copy this text", value); }
}
async function json(url) {
  const response = await fetch(url);
  if (!response.ok) throw Error("Download unavailable");
  return response.json();
}
function button(label, active, handler, color, paper) {
  const el = node("button", label);
  if (active != null) el.setAttribute("aria-pressed", active);
  if (color) {
    const swatch = node("i", null, paper ? "paper" : "dot");
    swatch.style.backgroundColor = color;
    el.prepend(swatch);
  }
  el.onclick = handler;
  return el;
}
function preset(name, mode) {
  const t = data.themes.find(t => t.preset === name);
  return {background:t.background, accent:t.accent_name, syntax:t.syntax_profile, mode, base:name};
}
function modeOf(p) {
  return p.mode === "auto" ? (system.matches ? "dark" : "light") : p.mode;
}
function resolve(p) {
  return data.themes.find(t => t.mode === modeOf(p) && t.background === p.background &&
    t.accent_name === p.accent && t.syntax_profile === p.syntax);
}
function readState() {
  const params = new URLSearchParams(location.search);
  const get = (key, allowed, fallback) => allowed.includes(params.get(key)) ? params.get(key) : fallback;
  const view = get("view", ["gallery","composer","compare"], "composer");
  const read = (id, name, mode) => {
    const p = preset(get(id, data.presets, name), get(id+"-mode", ["light","dark","auto"], mode));
    for (const [key, allowed] of [["background",data.backgrounds],["accent",data.accents],["syntax",data.profiles]]) {
      p[key] = get(id+"-"+key, allowed, p[key]);
    }
    return p;
  };
  const compare = view === "compare";
  state = {view, a:read("a","paper","dark"), b:read("b", compare ? "sage" : "paper", compare ? "dark" : "auto"),
    sync:params.get("sync") === "1", gallery:get("gallery",["both","light","dark"],"both"),
    language:get("sample",Object.keys(samples),"C++"), target:get("target",data.targets.map(t => t.id),"vscode"),
    format:get("format",["auto","single"],"auto")};
  render();
}
function writeState() {
  const q = new URLSearchParams({view:state.view});
  for (const key of ["a","b"]) {
    const p = state[key];
    q.set(key,p.base);
    q.set(key+"-mode",p.mode);
    const defaults = preset(p.base,p.mode);
    for (const field of ["background","accent","syntax"]) {
      if (p[field] !== defaults[field]) q.set(key+"-"+field,p[field]);
    }
  }
  if (state.sync) q.set("sync","1");
  if (state.view === "gallery") q.set("gallery",state.gallery);
  if (state.language !== "C++") q.set("sample",state.language);
  if (state.target !== "vscode") q.set("target",state.target);
  if (state.format !== "auto") q.set("format",state.format);
  history.pushState(null,"","?"+q);
  render();
}
function navigate(view) {
  if (state.view === view) return;
  if (view === "compare") {
    // Keep a customized specimen on the right. The untouched demo opens
    // with the two dark papers so their different undertones are visible.
    if (resolve(state.b).preset === "paper" && state.b.mode === "auto") {
      state.b = preset("sage","dark");
      state.a = preset("paper","dark");
    } else {
      state.a = preset(state.b.background === "paper" ? "sage" : "paper", state.b.mode);
    }
    side = "b";
  }
  state.sync = false;
  state.view = view;
  writeState();
}
function modify(fields) {
  Object.assign(state.b,fields);
  side = "b";
  writeState();
}
function controls(t, compare) {
  $("title").textContent = (compare ? "B · " : "") + (t.preset ? title(t.preset) : "Custom") + " " + title(t.mode);
  $("reset").textContent = "Reset to " + title(state.b.base);
  $("controls").replaceChildren();
  for (const [label, key, values] of [
    ["Appearance","mode",["light","dark","auto"]], ["Background","background",data.backgrounds],
    ["Accent","accent",data.accents], ["Syntax","syntax",data.profiles]
  ]) {
    const group = node("fieldset",null,key);
    group.append(node("legend",label));
    const grid = node("div",null,"choices");
    for (const value of values) {
      const example = resolve({...state.b,[key]:value});
      const color = key === "accent" ? example.accent.primary : key === "background" ? example.neutrals.bg : null;
      const el = button(value === "auto" ? "System" : title(value),state.b[key] === value,
        () => modify({[key]:value}),color,key === "background");
      el.dataset.choice = key + "-" + value;
      grid.append(el);
    }
    group.append(grid);
    $("controls").append(group);
  }
}
function gallery() {
  const grid = $("gallery");
  grid.replaceChildren();
  grid.classList.toggle("one",state.gallery !== "both");
  for (const name of data.presets) {
    for (const mode of ["light","dark"]) {
      if (!["both",mode].includes(state.gallery)) continue;
      const p = preset(name,mode), t = resolve(p);
      const card = node("article");
      const open = button(title(name)+" "+title(mode)+"  ↗",null,() => {
        state.b = p; navigate("composer"); scrollTo(0,0);
      });
      open.setAttribute("aria-label","Compose "+t.name);
      const sample = preview(t,{language:"C++",personal:null,compact:true});
      sample.querySelector(".code").removeAttribute("tabindex");
      card.append(open,sample);
      grid.append(card);
    }
  }
}
function editors(compare) {
  const root = $("editors");
  const previous = [...root.querySelectorAll(".code")].find(pane => pane.clientWidth);
  const x = previous?.scrollLeft || 0, y = previous?.scrollTop || 0;
  root.replaceChildren();
  root.dataset.side = side;
  for (const key of compare ? ["a","b"] : ["b"]) {
    const t = resolve(state[key]);
    const panel = node("article",null,"panel");
    if (compare) panel.append(node("h2",key.toUpperCase()+"   /   "+t.name.replace("Lacold ","")+(key === "a" ? "   ·   Pinned" : "")));
    panel.append(preview(t,{language:state.language,personal,selection,
      onLanguage:language => {state.language = language; personal = null; selection = 3; writeState();},
      onSelect:index => {
        selection = selection === index ? -1 : index;
        root.querySelectorAll(".line").forEach(line => line.classList.toggle("highlight", +line.dataset.line === selection+1));
      }}));
    root.append(panel);
  }
  const panes = root.querySelectorAll(".code");
  for (const pane of panes) {
    pane.scrollTo(x,y);
    pane.onscroll = () => {
      for (const other of panes) {
        if (other !== pane && other.clientWidth) other.scrollTo(pane.scrollLeft,pane.scrollTop);
      }
    };
  }
  $("example").hidden = personal === null;
}
function profile() {
  const t = resolve(state.b);
  return {background:t.background,accent:t.accent_name,syntax:t.syntax_profile,mode:state.format === "auto" ? "auto" : t.mode};
}
function exportTheme(t, compare) {
  const target = data.targets.find(item => item.id === state.target);
  const pair = state.format === "auto";
  $("target").value = target.id;
  $("format").value = state.format;
  $("format").options[1].text = title(t.mode)+" only";
  $("export-name").textContent = (compare ? "B · " : "") + t.name.replace(/ (Light|Dark)$/, "");
  $("command").textContent = "bin/lacold build --target "+target.id+" "+
    Object.entries(profile()).map(([key,value]) => "--"+key+" "+value).join(" ");
  const link = $("download");
  const path = indexes.get(target.id)?.[pair ? t.family_id : t.id];
  if (path) {
    link.href = path + "?v=" + encodeURIComponent(data.version);
    link.download = path.split("/").pop();
    const ext = path.split(".").pop();
    link.textContent = "Download "+(ext === "zip" || ext === "vsix" ? ext.toUpperCase() : "."+ext);
  } else {
    link.removeAttribute("href");
    link.textContent = "Loading…";
  }
  const note = pair && target.id !== "agy" ? (target.adaptive ? "Adaptive pair. " : "Select each appearance manually. ") : "";
  $("install").textContent = (path?.endsWith(".zip") ? "Unzip first. " : "") + target.install + " " +
    note + (target.syntax ? "" : "This target ignores syntax.");
  $("guide").href = data.repository+"/tree/master/targets/"+target.id;
  if (!indexes.has(target.id)) {
    indexes.set(target.id,null);
    json(target.index + "?v=" + encodeURIComponent(data.version)).then(index => {
      indexes.set(target.id,index);
      if (state.target === target.id) exportTheme(resolve(state.b),state.view === "compare");
    }).catch(() => { indexes.delete(target.id); notify("Could not load download index. Try again."); });
  }
}
function render() {
  const focus = document.activeElement?.dataset.choice;
  const compare = state.view === "compare", browsing = state.view === "gallery";
  if (compare && state.sync) {
    const {accent,syntax,mode} = state.b;
    Object.assign(state.a,{accent,syntax,mode});
  }
  const t = resolve(state.b);
  document.body.dataset.view = state.view;
  document.querySelectorAll("nav button").forEach(el => el.setAttribute("aria-current", el.dataset.view === state.view ? "page" : "false"));
  $("gallery").hidden = !browsing;
  $("studio").hidden = browsing;
  $("compare-tools").hidden = !compare;
  $("view-actions").replaceChildren();
  if (browsing) {
    $("presets").replaceChildren(node("h1","Preset gallery"));
    for (const mode of ["both","light","dark"]) {
      $("view-actions").append(button(title(mode),state.gallery === mode,() => { state.gallery = mode; writeState(); }));
    }
    gallery();
    return;
  }
  $("presets").replaceChildren(...data.presets.map(name => {
    const p = preset(name,state.b.mode);
    const el = button(title(name),t.preset === name,() => modify(p),resolve(p).accent.primary);
    el.dataset.choice = "preset-"+name;
    return el;
  }));
  $("view-actions").append(button("Copy link ↗",null,() => copy(location.href)));
  $("sync").checked = state.sync;
  $("switch").replaceChildren(...["a","b"].map(key => button(key.toUpperCase(),side === key,() => {side = key; render();})));
  controls(t,compare);
  editors(compare);
  exportTheme(t,compare);
  if (focus) document.querySelector('[data-choice="'+focus+'"]')?.focus({preventScroll:true});
}
async function start() {
  data = await json("themes.json");
  $("repo").href = data.repository;
  $("version").textContent = "Lacold  /  "+data.version;
  for (const target of data.targets) $("target").add(new Option(target.name,target.id));
  for (const el of document.querySelectorAll("nav button")) el.onclick = () => navigate(el.dataset.view);
  $("reset").onclick = () => modify(preset(state.b.base,state.b.mode));
  $("sync").onchange = () => {state.sync = $("sync").checked; writeState();};
  $("swap").onclick = () => { [state.a,state.b] = [state.b,state.a]; writeState(); };
  $("flip").onclick = () => {
    for (const p of [state.a,state.b]) p.mode = modeOf(p) === "light" ? "dark" : "light";
    writeState();
  };
  $("paste").onclick = () => { $("dialog").returnValue = "cancel"; $("source").value = personal ?? ""; $("dialog").showModal(); $("source").focus(); };
  $("dialog").onclose = () => {
    if ($("dialog").returnValue === "apply" && $("source").value) {
      personal = $("source").value; selection = -1; render();
    }
    $("source").value = "";
  };
  $("example").onclick = () => {personal = null; selection = 3; render();};
  for (const key of ["target","format"]) $(key).onchange = () => {state[key] = $(key).value; writeState();};
  $("copy").onclick = () => copy($("command").textContent);
  $("profile").onclick = () => {
    const blob = new Blob([JSON.stringify({profiles:{compiler:profile()}},null,2)+"\n"],{type:"application/json"});
    const link = node("a");
    link.href = URL.createObjectURL(blob);
    link.download = "profiles.json";
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href),1000);
  };
  window.onpopstate = readState;
  system.onchange = render;
  $("message").textContent = "";
  $("app").hidden = false;
  readState();
}
start().catch(() => notify("Could not load the theme catalog. Reload to retry."));
