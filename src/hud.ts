import "@fontsource/press-start-2p/cyrillic-400.css";
import "@fontsource/press-start-2p/latin-400.css";
import "./hud.css";
const patterns = [
  [
    "   ww",
    "   gg",
    "   dg",
    "   gg",
    "  gggg",
    "  glgg",
    "  wwww",
    "  wrrw",
    "  wwww",
    "  ggdg",
    "  dddd",
  ],
  [
    "       s",
    "      sws",
    "     sws",
    "    sws",
    "   sws",
    "  sws",
    "  ss",
    " br",
    "br",
    "b",
  ],
  [
    "  wwwww",
    " wwwwwws",
    " wrrrrrs",
    " wrrwrrs",
    " wrwwwrs",
    " wrrwrrs",
    " wrrrrrs",
    " wwwwwws",
    " sssssss",
  ],
  [
    " wwwwwww",
    "  b   b",
    "  byyyb",
    "   byb",
    "    b",
    "   b b",
    "  b y b",
    "  byyyb",
    " wwwwwww",
  ],
];
function icon(rows: string[]) {
  const c = document.createElement("canvas");
  c.width = c.height = 11;
  const ctx = c.getContext("2d")!,
    colors: Record<string, string> = {
      w: "#f6e7cc",
      s: "#87939e",
      g: "#569764",
      l: "#acd783",
      d: "#365549",
      r: "#c9493a",
      y: "#efb452",
      b: "#ac7751",
    };
  rows.forEach((row, y) =>
    [...row].forEach((ch, x) => {
      if (colors[ch]) {
        ctx.fillStyle = colors[ch];
        ctx.fillRect(x, y, 1, 1);
      }
    }),
  );
  return c;
}
export function hud() {
  const root = document.createElement("aside");
  root.innerHTML =
    '<section><div class="portrait"></div><div>ОБРЫГАН <small>УР. 1</small><div class="hp">100/100</div><div class="st">100/100</div></div></section><header>ДВОР</header><footer></footer><pre hidden></pre>';
  document.body.append(root);
  patterns.forEach((rows, i) => {
    const slot = document.createElement("div");
    slot.append(icon(rows), String(i + 1));
    root.querySelector("footer")!.append(slot);
  });
  return root.querySelector("pre")!;
}
