// Zima: vánoční čepice, sněžení, závěje na oknech, koulovačka a silvestrovský ohňostroj.
// Test bez čekání na prosinec: ZV_SEASON=winter (čepice + sníh hned), ZV_SEASON=newyear (ohňostroj za 20 s).

import AppKit
import QuartzCore

@MainActor enum Season {
    static let forced = ProcessInfo.processInfo.environment["ZV_SEASON"]
    static var enabled: Bool { UserDefaults.standard.object(forKey: "winter") as? Bool ?? true }
    static func setEnabled(_ v: Bool) { UserDefaults.standard.set(v, forKey: "winter"); refresh() }
    /// prosinec až Tři králové (6. 1.)
    private(set) static var winter = false
    private(set) static var christmas = false
    static func refresh() {
        guard enabled, forced != "off" else { winter = false; christmas = false; return }
        if forced == "winter" || forced == "newyear" { winter = true; christmas = true; return }
        let c = Calendar.current.dateComponents([.month, .day], from: Date())
        winter = c.month == 12 || (c.month == 1 && (c.day ?? 1) <= 6)
        christmas = c.month == 12 && (24...26).contains(c.day ?? 0)
    }
}

// MARK: - hlášky (5 jazyků)

@MainActor enum WL {
    // [cs, en, de, es, fr]
    static func p(_ v: [[String]]) -> [String] {
        switch L.lang { case .cs: return v[0]; case .en: return v[1]; case .de: return v[2]; case .es: return v[3]; case .fr: return v[4] }
    }
    static var snowStart: [String] { p([
        ["Sníh! SNÍH!", "Padá z nebe zmrzlý med?", "Zima. Konečně.", "Studí mě do tlapek.", "Brr. Ale je to hezký.", "Chytám vločky jazykem."],
        ["Snow! SNOW!", "Is the sky dropping frozen honey?", "Winter. Finally.", "My paws are cold.", "Brr. But it's pretty.", "Catching flakes with my tongue."],
        ["Schnee! SCHNEE!", "Fällt da gefrorener Honig vom Himmel?", "Winter. Endlich.", "Kalte Pfoten.", "Brr. Aber schön.", "Ich fange Flocken mit der Zunge."],
        ["¡Nieve! ¡NIEVE!", "¿Está cayendo miel congelada?", "Invierno. Por fin.", "Tengo las patas frías.", "Brr. Pero es bonito.", "Atrapo copos con la lengua."],
        ["Neige ! NEIGE !", "Il tombe du miel gelé ?", "L'hiver. Enfin.", "J'ai les pattes gelées.", "Brr. Mais c'est joli.", "J'attrape des flocons avec la langue."],
    ]) }
    static var throwBall: [String] { p([
        ["Chytej!", "Koulovačka!", "Tohle letí na tebe!", "Bum, sněhulo!", "Ty se nevyhneš."],
        ["Catch!", "Snowball fight!", "This one's for you!", "Incoming!", "You can't dodge this."],
        ["Fang!", "Schneeballschlacht!", "Der ist für dich!", "Achtung!", "Dem weichst du nicht aus."],
        ["¡Atrapa!", "¡Guerra de nieve!", "¡Esta es para ti!", "¡Ahí va!", "No la esquivas."],
        ["Attrape !", "Bataille de boules de neige !", "Celle-là est pour toi !", "Attention !", "Tu ne l'éviteras pas."],
    ]) }
    static var hit: [String] { p([
        ["Áá, za krk!", "To si vypiješ!", "Studený!", "Trefa. Grr.", "Tohle je válka."],
        ["Argh, down my neck!", "You'll pay for that!", "Cold!", "Direct hit. Grr.", "This means war."],
        ["Argh, in den Nacken!", "Das zahl ich dir heim!", "Kalt!", "Treffer. Grr.", "Das ist Krieg."],
        ["¡Ay, por el cuello!", "¡Me las pagarás!", "¡Frío!", "Diana. Grr.", "Esto es la guerra."],
        ["Aïe, dans le cou !", "Tu vas me le payer !", "Froid !", "Touché. Grr.", "C'est la guerre."],
    ]) }
    static var winterIdle: [String] { p([
        ["Ho ho ho. Teda grr.", "Ta čepice mi sluší, co?", "Dárky? Já chci med.", "Sněhulák by měl mít medový nos.", "V zimě se spí dvakrát tolik. Pravidlo.", "Kdo mi dá horký med?"],
        ["Ho ho ho. I mean, grr.", "This hat suits me, right?", "Presents? I want honey.", "A snowman needs a honey nose.", "In winter you sleep twice as much. Rule.", "Who's making hot honey?"],
        ["Ho ho ho. Ich meine, grr.", "Die Mütze steht mir, oder?", "Geschenke? Ich will Honig.", "Ein Schneemann braucht eine Honignase.", "Im Winter schläft man doppelt. Regel.", "Wer macht heißen Honig?"],
        ["Jo jo jo. Digo, grr.", "Este gorro me queda bien, ¿no?", "¿Regalos? Quiero miel.", "Un muñeco de nieve necesita nariz de miel.", "En invierno se duerme el doble. Regla.", "¿Quién hace miel caliente?"],
        ["Oh oh oh. Enfin, grr.", "Ce bonnet me va bien, non ?", "Des cadeaux ? Je veux du miel.", "Un bonhomme de neige a besoin d'un nez en miel.", "En hiver on dort deux fois plus. C'est la règle.", "Qui fait du miel chaud ?"],
    ]) }
    static var christmas: [String] { p([
        ["Veselé Vánoce! Kde je můj med pod stromečkem?", "Ježíšek ví, že jsem byl hodný. Skoro.", "Cukroví? Beru všechno."],
        ["Merry Christmas! Where's my honey under the tree?", "Santa knows I was good. Almost.", "Cookies? I'll take all of them."],
        ["Frohe Weihnachten! Wo ist mein Honig unterm Baum?", "Der Weihnachtsmann weiß, dass ich brav war. Fast.", "Plätzchen? Ich nehme alle."],
        ["¡Feliz Navidad! ¿Dónde está mi miel bajo el árbol?", "Papá Noel sabe que fui bueno. Casi.", "¿Galletas? Me las quedo todas."],
        ["Joyeux Noël ! Où est mon miel sous le sapin ?", "Le père Noël sait que j'ai été sage. Presque.", "Des biscuits ? Je prends tout."],
    ]) }
    static var countdown: String { p([["Deset!…"], ["Ten!…"], ["Zehn!…"], ["¡Diez!…"], ["Dix !…"]])[0] }
    static var newYear: [String] { p([
        ["Šťastný nový rok! 🎆", "Bum! Nový rok!", "Letos budu ještě drzejší.", "Předsevzetí: víc medu."],
        ["Happy New Year! 🎆", "Boom! New year!", "This year I'll be even cheekier.", "Resolution: more honey."],
        ["Frohes neues Jahr! 🎆", "Bumm! Neues Jahr!", "Dieses Jahr werde ich noch frecher.", "Vorsatz: mehr Honig."],
        ["¡Feliz Año Nuevo! 🎆", "¡Bum! ¡Año nuevo!", "Este año seré aún más descarado.", "Propósito: más miel."],
        ["Bonne année ! 🎆", "Boum ! Nouvelle année !", "Cette année je serai encore plus insolent.", "Résolution : plus de miel."],
    ]) }
}

// MARK: - pixelové obrázky

enum WinterArt {
    static func square(_ px: Int, _ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> CGImage {
        let ctx = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(red: r, green: g, blue: b, alpha: 1)
        ctx.fill(CGRect(x: 0, y: 0, width: px, height: px))
        return ctx.makeImage()!
    }
    static let flake = square(4, 1, 1, 1)
    static let spark = square(3, 1, 1, 1)
}

/// průhledný panel přes celou obrazovku s CAEmitterLayer (počítá GPU, ne my)
@MainActor final class EmitterPanel {
    let panel: OverlayPanel
    let layer = CAEmitterLayer()
    let frame: CGRect
    init(frame: CGRect, level: Int) {
        self.frame = frame
        panel = makePanel(frame.size, level: level)
        panel.ignoresMouseEvents = true
        let v = NSView(frame: NSRect(origin: .zero, size: frame.size))
        v.wantsLayer = true
        layer.frame = v.bounds
        layer.birthRate = 0
        v.layer?.addSublayer(layer)
        panel.contentView = v
        panel.setFrame(frame, display: false)
    }
    func close() { layer.birthRate = 0; panel.orderOut(nil); panel.close() }
}

// MARK: - závěj na okně

final class CapView: NSView {
    var depth: CGFloat = 0
    var mask: [Bool] = []      // po 6 bodech: true = zakryté jiným oknem
    var seed = 0
    override func draw(_ r: NSRect) {
        let px: CGFloat = 3
        let cols = Int(bounds.width / px)
        let snow = NSColor(white: 0.97, alpha: 1), shade = NSColor(red: 0.78, green: 0.86, blue: 0.95, alpha: 1)
        for i in 0..<cols {
            let x = CGFloat(i) * px
            let mi = Int(x / 6)
            if mi < mask.count && mask[mi] { continue }
            // kraje okna a náhodné hrbolky
            let edge = min(CGFloat(i), CGFloat(cols - 1 - i))
            let v = sin(Double(i * 7 + seed) * 12.9898) * 43758.5453
            let bump = CGFloat(v - floor(v)) * 2
            let h = max(0, min(depth + bump, edge * 1.5 + 1))
            let rows = Int((h / px).rounded())
            guard rows > 0 else { continue }
            shade.setFill(); NSRect(x: x, y: 0, width: px, height: px).fill()
            snow.setFill(); NSRect(x: x, y: px, width: px, height: CGFloat(rows - 1) * px).fill()
            if rows == 1 { snow.setFill(); NSRect(x: x, y: 1, width: px, height: px - 1).fill() }
        }
    }
}

@MainActor final class Cap {
    let panel: OverlayPanel
    let view = CapView()
    var depth: CGFloat = 0
    var origin = CGPoint.zero
    var shown = false
    init(_ id: Int) {
        panel = makePanel(NSSize(width: 10, height: 10), level: 0)
        panel.ignoresMouseEvents = true
        view.seed = id % 977
        panel.contentView = view
    }
    func close() { panel.orderOut(nil); panel.close() }
}

// MARK: - zima

@MainActor final class WinterFX {
    static let shared = WinterFX()

    var snowPanels: [EmitterPanel] = []
    var snowing = false
    var snowEnd: Double = 0
    var nextSnow: Double = 25          // první přeháňka chvíli po spuštění
    var lastSnow: Double = -1e9
    var caps: [Int: Cap] = [:]
    var capT: Double = 0
    var secT: Double = 0
    var fightCD: Double = 30
    var idleCD: Double = 90
    var balls: [(it: Item, from: Pet, to: Pet, round: Int)] = []
    var fireworks: [EmitterPanel] = []
    var fireworksEnd: Double = 0
    var nyTarget: Date?
    var nyStage = 0
    var hiddenNow = false

    // MARK: sníh

    func startSnow(_ dur: Double? = nil) {
        let d = dur ?? Double(rnd(100, 200))
        snowEnd = E.now + d
        guard !snowing else { return }
        snowing = true; lastSnow = E.now
        rebuildSnowPanels()
        for sp in snowPanels {
            sp.layer.birthRate = 1
            if !E.hidden { sp.panel.orderFrontRegardless() }
        }
        if let p = E.pets.filter({ $0.phys == .surface && $0.act != .sleep }).randomElement() {
            E.later(2) { p.say(L.r(WL.snowStart), dur: 2.4); p.showEmote(.star, 1.6) }
        }
    }

    func stopSnow() {
        guard snowing else { return }
        snowing = false; lastSnow = E.now
        for sp in snowPanels { sp.layer.birthRate = 0 }
        nextSnow = E.now + Double(rnd(15 * 60, 35 * 60))
        // vločky dopadají ještě chvíli, pak panely pryč
        let old = snowPanels
        snowPanels = []
        E.later(30) { old.forEach { $0.close() } }
    }

    func rebuildSnowPanels() {
        let frames = W.scrs.map(\.frame)
        if snowPanels.map(\.frame) == frames { return }
        snowPanels.forEach { $0.close() }
        snowPanels = frames.map { f in
            let sp = EmitterPanel(frame: f, level: 0)
            let em = sp.layer
            em.emitterShape = .line
            em.emitterPosition = CGPoint(x: f.width / 2, y: f.height + 8)
            em.emitterSize = CGSize(width: f.width * 1.25, height: 1)
            let c = CAEmitterCell()
            c.contents = WinterArt.flake
            c.magnificationFilter = CALayerContentsFilter.nearest.rawValue
            c.birthRate = Float(max(6, f.width / 80))
            c.lifetime = Float(f.height / 38 + 6)
            c.velocity = 42; c.velocityRange = 16
            c.emissionLongitude = -.pi / 2; c.emissionRange = 0.3
            c.xAcceleration = 5
            c.scale = 0.7; c.scaleRange = 0.35
            c.alphaRange = 0.35; c.alphaSpeed = -0.01
            em.emitterCells = [c]
            em.birthRate = snowing ? 1 : 0
            if snowing && !E.hidden { sp.panel.orderFrontRegardless() }
            return sp
        }
    }

    // MARK: závěje

    func updateCaps(_ dt: Double) {
        let cands = W.wins.filter { w in
            w.rect.width >= 160 && W.topUsable(w) && W.onScreen(P(w.rect.midX, w.rect.maxY))
        }.prefix(10)
        var seen = Set<Int>()
        for w in cands {
            seen.insert(w.id)
            let cap = caps[w.id] ?? Cap(w.id)
            caps[w.id] = cap
            // pohnul oknem → sníh spadl
            if cap.origin != .zero && (abs(cap.origin.x - w.rect.minX) > 2 || abs(cap.origin.y - w.rect.maxY) > 2) { cap.depth = 0 }
            cap.origin = P(w.rect.minX, w.rect.maxY)
            if snowing { cap.depth = min(9, cap.depth + CGFloat(dt) / 9) } else { cap.depth = max(0, cap.depth - CGFloat(dt) / 50) }
            layoutCap(cap, w)
        }
        for (id, cap) in caps where !seen.contains(id) {
            // okno zakryté/zavřené: pomalu taje i neviditelná
            cap.depth = max(0, cap.depth - CGFloat(dt) / 50)
            if cap.shown { cap.panel.orderOut(nil); cap.shown = false }
            if cap.depth <= 0 || W.byId[id] == nil { cap.close(); caps[id] = nil }
        }
    }

    func layoutCap(_ cap: Cap, _ w: Win) {
        let visible = cap.depth >= 1 && !E.hidden
        guard visible else { if cap.shown { cap.panel.orderOut(nil); cap.shown = false }; return }
        let h = (cap.depth + 6).rounded()
        let fr = NSRect(x: w.rect.minX.rounded(), y: (w.rect.maxY - 2).rounded(), width: w.rect.width.rounded(), height: h)
        var mask: [Bool] = []
        var x: CGFloat = 0
        while x < w.rect.width { mask.append(W.covered(P(w.rect.minX + x + 3, w.rect.maxY + 2), frontOf: w.z)); x += 6 }
        if cap.panel.frame != fr { cap.panel.setFrame(fr, display: false); cap.view.frame = NSRect(origin: .zero, size: fr.size); cap.view.needsDisplay = true }
        let d = (cap.depth * 2).rounded() / 2
        if mask != cap.view.mask || d != cap.view.depth { cap.view.mask = mask; cap.view.depth = d; cap.view.needsDisplay = true }
        if !cap.shown { cap.panel.orderFrontRegardless(); cap.shown = true }
    }

    var snowAround: Bool { snowing || E.now - lastSnow < 300 || caps.values.contains { $0.depth > 2 } }

    // MARK: koulovačka

    func throwBall(_ a: Pet, at b: Pet, round: Int) {
        guard a.phys == .surface, b.phys == .surface, !a.dead, !b.dead else { return }
        a.goal = nil; a.act = .idle; a.actT = 2
        a.face = b.pos.x > a.pos.x; a.updateFace()
        a.play(.crouch, 0.45)
        if round == 0 || chance(0.4) { a.say(L.r(WL.throwBall), dur: 1.5) }
        E.later(0.4) { [weak a, weak b] in
            guard let a = a, let b = b, a.phys == .surface, !a.dead, !b.dead else { return }
            let it = Item(.snowball)
            let start = a.body + P(a.face ? 10 : -10, 6)
            let tgt = b.body + P(0, -4)
            let T = clamp((tgt - start).len / 430, 0.45, 1.1)
            it.pos = start
            it.vel = P((tgt.x - start.x) / T, (tgt.y - start.y + 0.5 * GRAV * T * T) / T)
            it.phys = .air
            E.items.append(it)
            self.balls.append((it, a, b, round))
        }
    }

    func ballsStep() {
        for (i, bl) in balls.enumerated().reversed() {
            let it = bl.it
            if it.dead || it.phys != .air { if !it.dead { it.dead = true }; balls.remove(at: i); continue }
            let c = it.pos + P(0, 5)
            guard (c - bl.to.body).len < 17, bl.to.phys == .surface else { continue }
            it.dead = true
            balls.remove(at: i)
            let t = bl.to, f = bl.from
            t.ev("snowball hit")
            t.play(.shake, 0.9); t.showEmote(.star, 1.4)
            if chance(0.65) { t.say(L.r(WL.hit), dur: 1.6) }
            t.goal = nil
            if bl.round < 4 && chance(0.7) {
                E.later(rnd(1.0, 1.8)) { [weak t, weak f] in
                    guard let t = t, let f = f, abs(t.pos.x - f.pos.x) < 700 else { return }
                    self.throwBall(t, at: f, round: bl.round + 1)
                }
            }
        }
    }

    func maybeFight(_ dt: Double) {
        fightCD -= dt
        guard fightCD <= 0 else { return }
        let test = Season.forced == "winter"
        fightCD = test ? 3 : rnd(6, 12)
        guard snowAround, test || chance(snowing ? 0.35 : 0.2) else { return }
        let ps = E.pets.filter { $0.free && $0.onFloor && !$0.isBaby }
        guard let a = ps.randomElement(),
              let b = ps.first(where: { $0 !== a && $0.host == a.host && abs($0.pos.x - a.pos.x) > 70 && abs($0.pos.x - a.pos.x) < 560 && abs($0.pos.y - a.pos.y) < 30 })
        else { return }
        fightCD = test ? 20 : rnd(40, 90)
        a.ev("snowball -> \(b.name)")
        throwBall(a, at: b, round: 0)
    }

    // MARK: Silvestr

    func nyCheck() {
        if nyTarget == nil {
            if Season.forced == "newyear" { nyTarget = Date().addingTimeInterval(20) }
            else {
                let cal = Calendar.current
                let c = cal.dateComponents([.year, .month], from: Date())
                if let y = c.year, let m = c.month {
                    nyTarget = cal.date(from: DateComponents(year: m == 12 ? y + 1 : y, month: 1, day: 1))
                }
            }
        }
        guard let t = nyTarget else { return }
        let rel = t.timeIntervalSinceNow
        let key = "ny\(Calendar.current.component(.year, from: t))"
        guard rel > -1200, rel < 15, Season.enabled else { return }
        if Season.forced != "newyear" && UserDefaults.standard.bool(forKey: key) { return }
        if nyStage == 0 && rel <= 10 && rel > 0 {
            nyStage = 1
            if let p = E.pets.filter({ $0.phys == .surface }).randomElement() { p.say(WL.countdown, dur: 2) }
        }
        if nyStage <= 1 && rel <= 0 {
            nyStage = 2
            UserDefaults.standard.set(true, forKey: key)
            startFireworks(70)
            for (i, p) in E.pets.enumerated() {
                if p.phys == .home { p.callOut() }
                E.later(Double(i) * 0.8 + 0.5) { [weak p] in
                    guard let p = p, p.phys == .surface else { return }
                    p.goal = nil; p.play(.celebrate, 2.5); p.showEmote(.star, 2.5)
                    p.say(L.r(WL.newYear), dur: 3)
                }
            }
        }
    }

    func startFireworks(_ dur: Double) {
        fireworks.forEach { $0.close() }
        fireworksEnd = E.now + dur
        fireworks = W.scrs.map { s in
            let f = s.frame
            let sp = EmitterPanel(frame: f, level: 0)
            let em = sp.layer
            em.emitterShape = .line
            em.emitterPosition = CGPoint(x: f.width / 2, y: 0)
            em.emitterSize = CGSize(width: f.width * 0.8, height: 1)
            em.renderMode = .additive
            let rocket = CAEmitterCell()
            rocket.birthRate = Float(max(0.6, f.width / 1400))
            rocket.lifetime = 1.6
            rocket.velocity = CGFloat(f.height) * 0.62; rocket.velocityRange = CGFloat(f.height) * 0.12
            rocket.emissionLongitude = .pi / 2; rocket.emissionRange = 0.25
            rocket.yAcceleration = -CGFloat(f.height) * 0.12
            rocket.color = NSColor(white: 1, alpha: 0.9).cgColor
            rocket.redRange = 0.9; rocket.greenRange = 0.9; rocket.blueRange = 0.9
            let trail = CAEmitterCell()
            trail.contents = WinterArt.spark; trail.birthRate = 40; trail.lifetime = 0.4
            trail.velocity = 20; trail.emissionRange = .pi * 2; trail.alphaSpeed = -2.5; trail.scale = 0.6
            let burst = CAEmitterCell()
            burst.birthRate = 2000; burst.beginTime = 1.4; burst.duration = 0.08; burst.lifetime = 0.1
            let spark = CAEmitterCell()
            spark.contents = WinterArt.spark; spark.birthRate = 300; spark.lifetime = 1.6
            spark.velocity = 150; spark.velocityRange = 40; spark.emissionRange = .pi * 2
            spark.yAcceleration = -90; spark.alphaSpeed = -0.6; spark.scale = 0.9; spark.scaleSpeed = -0.3
            spark.magnificationFilter = CALayerContentsFilter.nearest.rawValue
            burst.emitterCells = [spark]
            rocket.emitterCells = [trail, burst]
            em.emitterCells = [rocket]
            em.birthRate = 1
            if !E.hidden { sp.panel.orderFrontRegardless() }
            return sp
        }
    }

    // MARK: tik (volá Engine.step každý snímek)

    func step(_ dt: Double) {
        // schovaní (video přes celou obrazovku): nic neukazovat
        if E.hidden != hiddenNow {
            hiddenNow = E.hidden
            for sp in snowPanels + fireworks { if hiddenNow { sp.panel.orderOut(nil) } else { sp.panel.orderFrontRegardless() } }
            if hiddenNow { for c in caps.values where c.shown { c.panel.orderOut(nil); c.shown = false } }
        }
        secT -= dt
        if secT <= 0 {
            secT = 1
            Season.refresh()
            nyCheck()
            if fireworksEnd > 0 && E.now > fireworksEnd {
                fireworksEnd = 0
                for sp in fireworks { sp.layer.birthRate = 0 }
                let old = fireworks; fireworks = []
                E.later(4) { old.forEach { $0.close() } }
            }
            if snowing { rebuildSnowPanels(); if E.now > snowEnd { stopSnow() } }
            else if Season.winter && E.now > nextSnow && !E.userIdle { startSnow() }
            if Season.winter && !E.hidden {
                idleCD -= 1
                if idleCD <= 0 {
                    idleCD = Double(rnd(200, 420))
                    if let p = E.pets.filter({ $0.free && $0.act != .sleep }).randomElement() {
                        p.say(L.r(Season.christmas && chance(0.6) ? WL.christmas : WL.winterIdle), dur: 2.6)
                    }
                }
            }
        }
        if E.hidden { return }
        capT -= dt
        if capT <= 0 && (snowing || !caps.isEmpty) { updateCaps(0.5 - capT); capT = 0.5 }
        if !balls.isEmpty { ballsStep() }
        if Season.winter || snowing { maybeFight(dt) }
    }
}
