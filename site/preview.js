export const samples = {
  "C++": ["Scores.cpp", `// Keep the lowest scores in order.
void keepLowest(std::vector<int>& scores) {
  const auto limit = 32;
  if (scores.empty())
    return;

  std::sort(scores.begin(), scores.end());
  if (scores.size() > limit) {
    scores.resize(limit);
    LOG_DEBUG("trimmed scores");
  }
}`],
  Ruby: ["fold.rb", `# Fold only additive identities.
class Simplifier
  def fold_add(lhs, rhs)
    return nil unless rhs.is_a?(Integer)
    return nil unless rhs.zero?

    log("fold: add zero")
    lhs
  end
end`],
  Rust: ["fold.rs", `// Preserve the original integer type.
fn fold_add(lhs: Value, rhs: i32) -> Option<Value> {
    match rhs {
        0 => {
            debug!("fold: add zero");
            Some(lhs)
        }
        _ => None,
    }
}`],
  Scheme: ["fold.scm", `;; Fold a known integer zero.
(define (fold-add lhs rhs)
  (cond
    ((and (integer? rhs) (zero? rhs))
     (display "fold: add zero")
     lhs)
    (else #f)))

(fold-add 'x 0)`],
  Markdown: ["notes.md", `# Constant folding

A small rule for **integer addition**.

## Preconditions

- The right operand is \`0\`.
- Both operands have the same type.

Keep the *original* value on the left.
See [the tests](./tests/).`]
};

export function node(tag, text, cls) {
  const el = document.createElement(tag);
  if (text != null) el.textContent = text;
  if (cls) el.className = cls;
  return el;
}

// This is a lexical preview. Keep pasted text out of markup, storage and URLs.
const chunks = /\/\/.*|;;.*|#[^!]*$|"(?:[^"\\]|\\.)*"|\b\d+\b|\w+|\s+|->|::|&\.|\?\.|!=|\|\||=>|<<|./gu;
const keywords = new Set("if else return auto nullptr class def end unless nil fn match let mut const define cond and true false while for public private import use struct enum void".split(" "));
const members = new Set([".", "->", "&.", "?."]);
const types = new Set(["int", "float", "double", "char", "bool", "i32", "u32", "usize", "vector", "string", "size_t"]);

function scope(words, i, language, params) {
  const token = words[i], prev = words[i-1], next = words[i+1];
  if (/^(\/\/|;;|#)/.test(token)) return "comment";
  if (token.startsWith('"')) return "string";
  if (/^\d/.test(token)) return "number";
  if (!/^\w/.test(token)) return "operator";
  // Include template calls and Ruby predicates. A comparison like x < 1 is not a call.
  const call = next === "(" || next === "<" && words[i+3] === ">" && words[i+4] === "(";
  // A member can share its name with another language's keyword, e.g. v.end().
  if (members.has(prev)) {
    if (language === "Ruby" || call || next === "::" && words[i+2] === "<") return "method";
    return "property";
  }
  if (keywords.has(token)) return "keyword";
  if (language === "Scheme" && prev === "(") return words[i-2] === "define" ? "definition" : "function";
  if (next === "::") return "namespace";
  const result = prev === "::" ? words[i-3] : prev === "*" ? words[i-2] : prev;
  if (prev === "fn" || prev === "def" || call && (result === "void" || types.has(result) ||
      /^[A-Z]/.test(result))) return "definition";
  if (/^[A-Z_]{2,}$/.test(token) || next === "!" && words[i+2] === "(") return "macro";
  if (types.has(token) || /^[A-Z]/.test(token)) return "type";
  if (call) return "function";
  return params.has(token) ? "parameter" : "variable";
}

export function tokens(line, language, params = new Set()) {
  if (language === "Markdown") {
    if (/^#/.test(line)) return [[line, "keyword"]];
    return line.split(/(\*[^*]+\*|`[^`]+`|\[[^\]]+\]\([^)]+\))/).map(part =>
      [part, ({"*":"parameter", "`":"string", "[":"link"})[part[0]] || "variable"]);
  }
  const parts = line.match(chunks) ?? [];
  const words = parts.filter(part => !/^\s/.test(part));
  let i = 0;
  return parts.map(part => [part, /^\s/.test(part) ? "" : scope(words, i++, language, params)]);
}

export function preview(theme, {language, personal, compact, onLanguage, selection, onSelect}) {
  const frame = node("div", null, "frame" + (compact ? " compact" : ""));
  const {neutrals: n, accent: a, semantics: s, syntax} = theme;
  for (const [name, value] of Object.entries({...n, primary:a.primary, select:a.selection, selected:s.selection_fg, error:s.red, warn:s.orange, add:s.green})) {
    frame.style.setProperty("--" + name, value);
  }
  const [file, example] = samples[language];
  const bar = node("div", null, "bar");
  bar.append(node("span", personal === null ? file : "Scratch", "tab"));
  if (!compact) {
    const select = node("select");
    select.setAttribute("aria-label", "Sample language");
    for (const key of Object.keys(samples)) select.add(new Option(key, key, false, language === key));
    select.onchange = () => onLanguage(select.value);
    bar.append(select);
  } else bar.append(node("span", theme.name.replace("Lacold ", ""), "specimen-name"));
  const core = node("div", null, "core");
  const rail = node("div", null, "rail");
  rail.setAttribute("aria-hidden", "true");
  for (const d of ["M8 3H4v14h11v-5 M8 3l7 7H8z M9 21h11V7h-4", "M17 10a7 7 0 1 0-14 0 7 7 0 0 0 14 0M15 15l6 6", "M6 8v9m0-3c0-4 12 0 12-7M9 5a3 3 0 1 1-6 0 3 3 0 1 1 6 0M9 19a3 3 0 1 1-6 0 3 3 0 1 1 6 0M21 4a3 3 0 1 1-6 0 3 3 0 1 1 6 0"]) {
    const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    const path = document.createElementNS(svg.namespaceURI, "path");
    svg.setAttribute("viewBox", "0 0 24 24"); path.setAttribute("d", d);
    svg.append(path); rail.append(svg);
  }
  const code = node("div", null, "code");
  code.tabIndex = 0;
  code.setAttribute("aria-label", theme.name + " code");
  const params = new Set(personal !== null ? [] : language === "C++" ? ["scores"] : ["lhs", "rhs"]);
  const lines = (personal ?? example).split("\n");
  lines.forEach((line, i) => {
    const row = node("div", null, "line");
    row.dataset.line = i + 1;
    const demo = personal === null && !compact;
    if (demo && i === 6) row.classList.add("current");
    if (demo && [4,7,8].includes(i)) row.classList.add(i === 4 ? "removed" : "added");
    const content = node("span");
    for (const [text, role] of tokens(line, language, params)) {
      if (!role) { content.append(text); continue; }
      const part = node("span", text, role);
      part.style.color = role === "comment" ? n.muted : syntax[role];
      if (theme.bold_structure && ["keyword","definition"].includes(role)) part.style.fontWeight = "bold";
      if (demo && text === "LOG_DEBUG") part.classList.add("diagnostic");
      content.append(part);
    }
    if (demo && i === 6) content.append(node("i", null, "caret"));
    row.append(content);
    if (!compact) {
      if (i === selection) row.classList.add("highlight");
      row.onclick = () => onSelect(i);
    }
    code.append(row);
  });
  core.append(rail, code);
  frame.append(bar, core);
  if (!compact) {
    const status = node("div", null, "status");
    status.append(node("span", "⑂  main"), node("span", "＋2  −1", "diff"), node("span", "△ 1", "warning"));
    const ansi = node("div", null, "ansi");
    ansi.setAttribute("aria-label", "Terminal ANSI palette");
    Object.entries(theme.ansi).forEach(([name, color]) => {
      const swatch = node("span");
      swatch.title = name + " " + color;
      swatch.style.backgroundColor = color;
      ansi.append(swatch);
    });
    status.append(ansi, node("span", "UTF-8"));
    frame.append(status);
  }
  return frame;
}
