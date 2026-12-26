import Phaser from "phaser";
import { hero, sheets, facing, direction } from "./animation";
import {
  yard,
  map,
  world,
  grid,
  cell,
  key,
  random,
  footprints,
  type Point,
} from "./world";
import { Navigation, Walker } from "./navigation";
import { terrain, objectArt } from "./art";
import { hud } from "./hud";
const zoomRange = [0.4, 2.5];
class Yard extends Phaser.Scene {
  covers: { image: Phaser.GameObjects.Image; width: number; height: number }[] =
    [];
  layout = yard();
  player = new Walker({ x: 23, y: 23 }, new Navigation(this.layout.walls));
  actor!: Phaser.GameObjects.Sprite;
  ring!: Phaser.GameObjects.Container;
  debug!: Phaser.GameObjects.Graphics;
  mesh!: Phaser.GameObjects.Graphics;
  panel!: HTMLPreElement;
  keys!: Record<string, Phaser.Input.Keyboard.Key>;
  looking = direction({ x: 1, y: 1 });
  factor = 1;
  preload() {
    for (const [name, path] of Object.entries(sheets))
      this.load.spritesheet(name, path, { frameWidth: 64, frameHeight: 72 });
  }
  create() {
    this.panel = hud();
    this.textures.addCanvas("yard", terrain());
    this.add
      .image(0, -map.h / 2, "yard")
      .setOrigin(0.5, 0)
      .setScale(2)
      .setDepth(-10);
    const rand = random(map.seed);
    for (const prop of this.layout.props) {
      const { x, y } = world(prop),
        variant = Math.floor(rand() * 3),
        id = prop.kind + variant;
      if (!this.textures.exists(id))
        this.textures.addCanvas(id, objectArt(prop.kind, variant));
      const [w, h] = footprints[prop.kind];
      this.add
        .ellipse(x + 10, y + 3, (w + h) * 26, (w + h) * 10, 0x211c2b, 0.33)
        .setDepth(-9);
      const image = this.add
        .image(x, y, id)
        .setOrigin(0.5, 210 / 240)
        .setScale(2)
        .setFlipX(prop.flip)
        .setDepth(y);
      this.covers.push({
        image,
        width: (w + h) * 16 + (prop.kind === "tree" ? 30 : 0),
        height: {
          tree: 155,
          house: 330,
          swing: 80,
          lamp: 130,
          bench: 38,
          bin: 46,
          car: 65,
          sand: 12,
        }[prop.kind],
      });
    }
    for (const name of Object.keys(sheets)) {
      this.anims.create({
        key: name,
        frames: hero.order.map((frame) => ({ key: name, frame })),
        frameRate: hero.fps,
        repeat: -1,
      });
    }
    this.mesh = this.add.graphics().setDepth(-5).setVisible(false);
    this.debug = this.add.graphics().setDepth(5000).setVisible(false);
    for (let i = 0; i <= map.size; i++)
      for (const horizontal of [false, true]) {
        const a = world({ x: i - 0.5, y: -0.5 }),
          b = world({ x: i - 0.5, y: map.size - 0.5 });
        this.mesh
          .lineStyle(1, 0xffffff, 0.48)
          .lineBetween(
            horizontal ? -a.x : a.x,
            a.y,
            horizontal ? -b.x : b.x,
            b.y,
          );
      }
    this.ring = this.add.container(0, 0, [
      this.add
        .ellipse(0, 0, hero.ring[0], hero.ring[1], 0xff2424, 0.3)
        .setStrokeStyle(2, 0xff3838, 0.84),
      this.add.ellipse(0, 0, 30, 10, 0x1b1218, 0.52),
    ]);
    this.actor = this.add
      .sprite(0, 0, "SE", hero.idle)
      .setOrigin(hero.origin.x, hero.origin.y)
      .setScale(hero.scale);
    const kb = this.input.keyboard!;
    this.keys = kb.addKeys("W,A,S,D,UP,DOWN,LEFT,RIGHT") as typeof this.keys;
    kb.addCapture("F3,SPACE,ESC");
    kb.on("keydown-G", () => (this.mesh.visible = !this.mesh.visible));
    kb.on("keydown-F3", () => {
      this.debug.visible = !this.debug.visible;
      this.panel.hidden = !this.debug.visible;
    });
    kb.on("keydown-ESC", () => (this.player.route = []));
    kb.on("keydown-SPACE", () => this.follow(1));
    this.input.on(
      "wheel",
      (_p: unknown, _o: unknown, _dx: number, dy: number) => {
        this.factor = Phaser.Math.Clamp(
          this.factor * (dy > 0 ? 1 / 1.15 : 1.15),
          0.45,
          2.3,
        );
        this.resizeCamera();
      },
    );
    this.input.on("pointerdown", (pointer: Phaser.Input.Pointer) => {
      if (!pointer.leftButtonDown()) return;
      const p = this.cameras.main.getWorldPoint(pointer.x, pointer.y);
      const route = this.player.nav.path(this.player.position, grid(p));
      this.player.route = route;
      const mark = this.add
        .ellipse(p.x, p.y, 24, 12)
        .setStrokeStyle(2, route.length ? 0xffdf98 : 0xee4422)
        .setDepth(-2);
      this.tweens.add({
        targets: mark,
        alpha: 0,
        scale: 1.6,
        duration: 600,
        onComplete: () => mark.destroy(),
      });
    });
    this.scale.on("resize", this.resizeCamera, this);
    this.resizeCamera();
  }
  resizeCamera() {
    const cam = this.cameras.main;
    cam.roundPixels = true;
    cam.setZoom(
      Phaser.Math.Clamp(
        (cam.height / 850) * this.factor,
        ...(zoomRange as [number, number]),
      ),
    );
    cam.setBounds(
      (-map.size * map.w) / 2,
      -300,
      map.size * map.w,
      map.size * map.h + 320,
    );
    this.follow(1);
  }
  follow(t: number) {
    const cam = this.cameras.main,
      p = world(this.player.position);
    cam.scrollX += (p.x - cam.width / 2 - cam.scrollX) * t;
    cam.scrollY += (p.y - cam.height / 2 - cam.scrollY) * t;
  }
  update(_time: number, delta: number) {
    const held = (a: string, b: string) =>
      Number(this.keys[a].isDown || this.keys[b].isDown);
    const v = this.player.move(
      {
        x: held("D", "RIGHT") - held("A", "LEFT"),
        y: held("S", "DOWN") - held("W", "UP"),
      },
      delta / 1000,
    );
    const moving = Math.hypot(v.x, v.y) > 1e-6;
    if (moving) this.looking = direction(v);
    const { name, flip } = facing(this.looking);
    if (moving) this.actor.play(name, true);
    else this.actor.stop().setTexture(name, hero.idle);
    const p = world(this.player.position);
    this.actor
      .setFlipX(flip)
      .setPosition(p.x + hero.offset.x, p.y + hero.offset.y)
      .setDepth(p.y + 0.01);
    this.ring.setPosition(p.x, p.y).setDepth(p.y);
    for (const { image, width, height } of this.covers) {
      const behind = image.y - p.y;
      image.alpha =
        behind > 0 && behind < height && Math.abs(image.x - p.x) < width
          ? 0.46
          : 1;
    }
    this.follow(1 - Math.exp(-delta / 110));
    if (this.debug.visible) this.drawDebug(p, moving);
  }
  drawDebug(p: Point, moving: boolean) {
    const g = this.debug.clear();
    for (const id of this.layout.walls) {
      const [i, j] = id.split(",").map(Number),
        { x, y } = world({ x: i, y: j });
      g.fillStyle(0xff0022, 0.3).fillPoints(
        [
          { x: x - map.w / 2, y },
          { x, y: y - map.h / 2 },
          { x: x + map.w / 2, y },
          { x, y: y + map.h / 2 },
        ],
        true,
      );
    }
    g.lineStyle(2, 0x88ffff)
      .strokeCircle(p.x, p.y, 4)
      .beginPath()
      .moveTo(p.x, p.y);
    for (const q of this.player.route) {
      const t = world(q);
      g.lineTo(t.x, t.y);
    }
    g.strokePath();
    const mouse = this.input.activePointer,
      cam = this.cameras.main;
    this.panel.textContent = [
      Math.round(this.game.loop.actualFps) +
        " FPS   zoom " +
        cam.zoom.toFixed(2),
      "XY " + Math.round(p.x) + " " + Math.round(p.y),
      "cell " +
        key(cell(this.player.position)) +
        "  cursor " +
        key(cell(grid(cam.getWorldPoint(mouse.x, mouse.y)))),
      this.looking +
        " " +
        (moving ? "Walk" : "Idle") +
        " #" +
        this.actor.frame.name,
      "objects " +
        this.layout.props.length +
        "  A* " +
        this.player.route.length,
    ].join("\n");
  }
}
new Phaser.Game({
  type: Phaser.CANVAS,
  pixelArt: true,
  backgroundColor: "#292a30",
  scale: { mode: Phaser.Scale.RESIZE, width: "100%", height: "100%" },
  scene: Yard,
});
