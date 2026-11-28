// YupZ0 Hub side panel. Talks to Open WebUI's OpenAI-compatible API on your pod.
const $ = (id) => document.getElementById(id);
let cfg = { hubUrl: "", apiKey: "", model: "" };
let history = [];      // chat history sent to the model
let pendingPlan = null; // { tabId, actions }

// ---------- settings ----------
async function loadCfg() {
  cfg = Object.assign(cfg, await chrome.storage.local.get(["hubUrl", "apiKey", "model"]));
  $("hubUrl").value = cfg.hubUrl || "";
  $("apiKey").value = cfg.apiKey || "";
  if (cfg.model) addModelOption(cfg.model, true);
  if (!cfg.hubUrl || !cfg.apiKey) $("settings").hidden = false;
}
function addModelOption(id, selected) {
  if ([...$("model").options].some((o) => o.value === id)) return;
  const o = document.createElement("option");
  o.value = id; o.textContent = id; o.selected = !!selected;
  $("model").appendChild(o);
}
$("toggleSettings").onclick = () => ($("settings").hidden = !$("settings").hidden);
$("save").onclick = async () => {
  cfg.hubUrl = $("hubUrl").value.trim().replace(/\/+$/, "");
  cfg.apiKey = $("apiKey").value.trim();
  cfg.model = $("model").value;
  await chrome.storage.local.set(cfg);
  $("settingsMsg").textContent = "Saved.";
};
$("loadModels").onclick = async () => {
  cfg.hubUrl = $("hubUrl").value.trim().replace(/\/+$/, "");
  cfg.apiKey = $("apiKey").value.trim();
  try {
    const r = await fetch(cfg.hubUrl + "/api/models", { headers: { Authorization: "Bearer " + cfg.apiKey } });
    if (!r.ok) throw new Error("HTTP " + r.status);
    const j = await r.json();
    $("model").innerHTML = "";
    (j.data || []).forEach((m) => addModelOption(m.id, m.id === cfg.model));
    $("settingsMsg").textContent = `Found ${(j.data || []).length} models. Pick one and press Save.`;
  } catch (e) {
    $("settingsMsg").textContent = "Couldn't reach the hub: " + e.message;
  }
};

// ---------- chat log ----------
function show(text, cls) {
  const d = document.createElement("div");
  d.className = "msg " + cls; d.textContent = text;
  $("log").appendChild(d); $("log").scrollTop = $("log").scrollHeight;
}

// ---------- page reading (runs inside the tab) ----------
function readPageInTab() {
  const sel = 'a[href], button, input:not([type=hidden]), textarea, select, [role=button], [role=link], [contenteditable=true]';
  const els = [...document.querySelectorAll(sel)].filter((el) => {
    const r = el.getBoundingClientRect();
    const s = getComputedStyle(el);
    return r.width > 0 && r.height > 0 && s.visibility !== "hidden" && s.display !== "none";
  }).slice(0, 150);
  const items = els.map((el, i) => {
    el.setAttribute("data-hub-id", String(i));
    const label = (el.getAttribute("aria-label") || el.innerText || el.value || el.placeholder || el.title || el.name || "").trim().replace(/\s+/g, " ").slice(0, 80);
    const kind = el.tagName.toLowerCase() + (el.type ? ":" + el.type : "");
    return `${i} [${kind}] ${label}`;
  });
  return {
    url: location.href,
    title: document.title,
    text: (document.body.innerText || "").replace(/\n{3,}/g, "\n\n").slice(0, 6000),
    items: items.join("\n"),
  };
}

// ---------- running actions (runs inside the tab) ----------
function runActionsInTab(actions) {
  const out = [];
  const byId = (id) => document.querySelector(`[data-hub-id="${id}"]`);
  const setValue = (el, text) => {
    el.focus();
    if (el.isContentEditable) { el.textContent = text; }
    else {
      const proto = el.tagName === "TEXTAREA" ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
      const setter = Object.getOwnPropertyDescriptor(proto, "value").set;
      setter.call(el, text);
    }
    el.dispatchEvent(new Event("input", { bubbles: true }));
    el.dispatchEvent(new Event("change", { bubbles: true }));
  };
  for (const a of actions) {
    try {
      if (a.do === "scroll") { window.scrollBy(0, Number(a.dy) || 600); out.push("scrolled"); continue; }
      const el = byId(a.id);
      if (!el) { out.push(`item ${a.id} not found`); continue; }
      el.scrollIntoView({ block: "center" });
      if (a.do === "click") { el.click(); out.push(`clicked ${a.id}`); }
      else if (a.do === "type") { setValue(el, String(a.text ?? "")); out.push(`typed into ${a.id}`); }
      else if (a.do === "enter") {
        el.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", code: "Enter", bubbles: true }));
        if (el.form) el.form.requestSubmit();
        out.push(`pressed Enter on ${a.id}`);
      } else out.push(`skipped unknown step "${a.do}"`);
    } catch (e) { out.push(`step failed: ${e.message}`); }
  }
  return out;
}

async function activeTab() {
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  return tab;
}
async function pageContext(tab) {
  const [res] = await chrome.scripting.executeScript({ target: { tabId: tab.id }, func: readPageInTab });
  return res.result;
}

// ---------- calling the hub ----------
async function callHub(messages) {
  if (!cfg.hubUrl || !cfg.apiKey || !cfg.model) throw new Error("Fill in Settings first (URL, key, model).");
  const r = await fetch(cfg.hubUrl + "/api/chat/completions", {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: "Bearer " + cfg.apiKey },
    body: JSON.stringify({ model: cfg.model, messages, stream: false }),
  });
  if (!r.ok) throw new Error("Hub replied HTTP " + r.status);
  const j = await r.json();
  return j.choices?.[0]?.message?.content ?? "";
}

async function send(mode) {
  const q = $("prompt").value.trim();
  if (!q) return;
  $("prompt").value = "";
  show(q, "you");
  try {
    const tab = await activeTab();
    let userContent = q;
    if ($("usePage").checked || mode === "act") {
      const p = await pageContext(tab);
      userContent = `PAGE: ${p.title}\nURL: ${p.url}\n\nPAGE TEXT:\n${p.text}\n\nCLICKABLE ITEMS (id [kind] label):\n${p.items}\n\nREQUEST: ${q}`;
    }
    const system = mode === "act"
      ? 'You control a web page for the user. Reply with ONLY JSON: {"say":"one short sentence","actions":[...]}. Allowed actions: {"do":"click","id":N}, {"do":"type","id":N,"text":"..."}, {"do":"enter","id":N}, {"do":"scroll","dy":600}. Use ids from CLICKABLE ITEMS. Never buy, pay, delete, or submit passwords; if the request needs that, return no actions and say so in "say".'
      : "You are the user's assistant inside their browser. Answer briefly and plainly.";
    const messages = [{ role: "system", content: system }, ...history.slice(-8), { role: "user", content: userContent }];
    const reply = await callHub(messages);
    history.push({ role: "user", content: q }, { role: "assistant", content: reply });

    if (mode !== "act") { show(reply, "hub"); return; }
    const m = reply.match(/\{[\s\S]*\}/);
    if (!m) { show(reply, "hub"); return; }
    const plan = JSON.parse(m[0]);
    show(plan.say || "Here's the plan.", "hub");
    const actions = Array.isArray(plan.actions) ? plan.actions : [];
    if (!actions.length) return;
    pendingPlan = { tabId: tab.id, actions };
    $("planList").innerHTML = "";
    actions.forEach((a) => {
      const li = document.createElement("li");
      li.textContent = a.do === "type" ? `type "${a.text}" into item ${a.id}` : a.do === "scroll" ? `scroll ${a.dy || 600}px` : `${a.do} item ${a.id}`;
      $("planList").appendChild(li);
    });
    $("plan").hidden = false;
  } catch (e) {
    show("Error: " + e.message, "err");
  }
}

$("ask").onclick = () => send("ask");
$("act").onclick = () => send("act");
$("cancel").onclick = () => { pendingPlan = null; $("plan").hidden = true; };
$("run").onclick = async () => {
  if (!pendingPlan) return;
  const { tabId, actions } = pendingPlan;
  pendingPlan = null; $("plan").hidden = true;
  try {
    const [res] = await chrome.scripting.executeScript({ target: { tabId }, func: runActionsInTab, args: [actions] });
    show("Done: " + res.result.join(", "), "hub");
  } catch (e) { show("Error: " + e.message, "err"); }
};

loadCfg();
