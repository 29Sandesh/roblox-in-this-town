import AppKit
import AVFoundation
import CoreVideo
import SceneKit
import Metal

struct Episode: Decodable {
    let title: String
    let durationSeconds: Int
    let fps: Int
    let width: Int
    let height: Int
    let narratorVoice: String
    let narrationRate: Int
    let clips: [Clip]
}

struct Clip: Decodable {
    let number: Int
    let narration: String
    let shots: [Shot]
}

struct Shot: Decodable {
    let start: Double
    let end: Double
    let framing: String
    let move: String
    let focus: [Double]
    let distance: Double?
    let action: String
}

struct V3 {
    var x: Float
    var y: Float
    var z: Float

    var scn: SCNVector3 { SCNVector3(x, y, z) }
}

final class PersonRig {
    let root = SCNNode()
    let shadow: SCNNode
    let leftArm: SCNNode
    let rightArm: SCNNode
    let leftLeg: SCNNode
    let rightLeg: SCNNode
    let mouth: SCNNode

    init(name: String, shirt: NSColor, pants: NSColor, hair: NSColor, hat: Bool = false, skin: NSColor = .systemYellow) {
        root.name = name
        let torso = box(1.55, 1.65, 0.82, shirt)
        torso.position.y = 2.0
        root.addChildNode(torso)

        let head = box(1.28, 1.28, 1.02, skin)
        head.position = SCNVector3(0, 3.55, 0.02)
        root.addChildNode(head)

        let hairNode = box(1.32, 0.34, 1.04, hair)
        hairNode.position = SCNVector3(0, 4.12, -0.02)
        root.addChildNode(hairNode)
        if name == "Mayor" {
            let sidePart = box(0.35, 0.2, 1.06, hair)
            sidePart.position = SCNVector3(0.43, 3.96, 0.0)
            root.addChildNode(sidePart)
        }
        if name == "Bus Driver" {
            let cap = box(1.38, 0.3, 1.1, NSColor(calibratedRed: 0.97, green: 0.57, blue: 0.12, alpha: 1))
            cap.position = SCNVector3(0, 4.26, 0.02)
            root.addChildNode(cap)
            let brim = box(1.55, 0.1, 0.45, NSColor(calibratedRed: 0.9, green: 0.42, blue: 0.08, alpha: 1))
            brim.position = SCNVector3(0, 4.12, 0.33)
            root.addChildNode(brim)
        }
        if name.hasPrefix("Kid") {
            let colors = [
                NSColor(calibratedRed: 0.15, green: 0.72, blue: 0.96, alpha: 1),
                NSColor(calibratedRed: 0.95, green: 0.3, blue: 0.55, alpha: 1),
                NSColor(calibratedRed: 0.95, green: 0.68, blue: 0.11, alpha: 1)
            ]
            let backpack = box(0.8, 0.95, 0.36, colors[name == "Kid One" ? 0 : name == "Kid Two" ? 1 : 2])
            backpack.position = SCNVector3(0, 2.0, -0.5)
            root.addChildNode(backpack)
        }

        for x in [-0.29, 0.29] {
            let eye = sphere(0.095, .black)
            eye.position = SCNVector3(Float(x), 3.64, 0.55)
            root.addChildNode(eye)
            let glint = sphere(0.025, .white)
            glint.position = SCNVector3(Float(x) + 0.025, 3.67, 0.625)
            root.addChildNode(glint)
        }
        mouth = box(0.32, 0.07, 0.035, NSColor(calibratedRed: 0.57, green: 0.16, blue: 0.16, alpha: 1))
        mouth.position = SCNVector3(0, 3.28, 0.56)
        root.addChildNode(mouth)

        leftArm = SCNNode()
        rightArm = SCNNode()
        for (arm, x) in [(leftArm, -1.02), (rightArm, 1.02)] {
            arm.position = SCNVector3(Float(x), 2.78, 0)
            let limb = box(0.5, 1.55, 0.55, shirt)
            limb.position.y = -0.75
            arm.addChildNode(limb)
            root.addChildNode(arm)
        }
        if name == "Mayor" {
            let paddleHandle = box(0.12, 0.8, 0.12, NSColor(calibratedRed: 0.42, green: 0.22, blue: 0.12, alpha: 1))
            paddleHandle.position = SCNVector3(0, -1.8, 0.08)
            rightArm.addChildNode(paddleHandle)
            let paddle = box(0.72, 0.72, 0.1, NSColor(calibratedRed: 0.91, green: 0.12, blue: 0.15, alpha: 1))
            paddle.position = SCNVector3(0, -2.35, 0.08)
            rightArm.addChildNode(paddle)
        }

        leftLeg = SCNNode()
        rightLeg = SCNNode()
        for (leg, x) in [(leftLeg, -0.39), (rightLeg, 0.39)] {
            leg.position = SCNVector3(Float(x), 1.15, 0)
            let limb = box(0.62, 1.42, 0.68, pants)
            limb.position.y = -0.7
            leg.addChildNode(limb)
            let shoe = box(0.68, 0.34, 0.96, .black)
            shoe.position = SCNVector3(0, -1.35, 0.13)
            leg.addChildNode(shoe)
            root.addChildNode(leg)
        }

        if name == "Dad" {
            let collar = box(1.62, 0.22, 0.86, .white)
            collar.position.y = 2.73
            root.addChildNode(collar)
        }
        if name == "Mom" {
            let skirt = box(1.65, 0.7, 0.94, .white)
            skirt.position.y = 1.31
            root.addChildNode(skirt)
            let bun = sphere(0.36, hair)
            bun.position = SCNVector3(0.42, 4.24, -0.3)
            root.addChildNode(bun)
        }
        if name == "Green Hat Kid" || hat {
            let cap = box(1.5, 0.39, 1.14, NSColor(calibratedRed: 0.34, green: 0.94, blue: 0.12, alpha: 1))
            cap.position = SCNVector3(0, 4.35, 0)
            root.addChildNode(cap)
            let brim = box(1.56, 0.12, 0.82, NSColor(calibratedRed: 0.21, green: 0.72, blue: 0.08, alpha: 1))
            brim.position = SCNVector3(0, 4.23, 0.28)
            root.addChildNode(brim)
            for x in [-0.38, 0.0, 0.38] {
                let alienEye = sphere(0.09, NSColor(calibratedRed: 0.03, green: 0.32, blue: 0.08, alpha: 1))
                alienEye.position = SCNVector3(Float(x), 4.38, 0.57)
                root.addChildNode(alienEye)
            }
            for x in [-0.73, 0.73] {
                let flap = box(0.24, 0.44, 0.36, NSColor(calibratedRed: 0.25, green: 0.8, blue: 0.08, alpha: 1))
                flap.position = SCNVector3(Float(x), 4.0, 0.1)
                root.addChildNode(flap)
            }
            let antenna = SCNCylinder(radius: 0.055, height: 0.38)
            antenna.firstMaterial?.diffuse.contents = NSColor(calibratedRed: 0.2, green: 0.75, blue: 0.1, alpha: 1)
            let antennaNode = SCNNode(geometry: antenna)
            antennaNode.position = SCNVector3(0, 4.72, -0.15)
            root.addChildNode(antennaNode)
            let tip = sphere(0.13, NSColor(calibratedRed: 0.95, green: 0.94, blue: 0.12, alpha: 1))
            tip.position = SCNVector3(0, 4.93, -0.15)
            root.addChildNode(tip)
        }

        if name == "Mayor" {
            let sash = box(0.37, 1.8, 0.91, NSColor(calibratedRed: 0.84, green: 0.12, blue: 0.15, alpha: 1))
            sash.eulerAngles.z = -0.36
            sash.position = SCNVector3(0.15, 2.0, 0.45)
            root.addChildNode(sash)
        }

        shadow = makeShadow(color: NSColor(calibratedWhite: 0.07, alpha: 0.7))
    }

    func setPosition(_ x: Float, _ z: Float) {
        root.position = SCNVector3(x, 0, z)
        shadow.position.x = CGFloat(x)
        shadow.position.z = CGFloat(z)
    }

    func walk(_ amount: Float, armsRaised: Bool = false) {
        leftLeg.eulerAngles.x = CGFloat(amount)
        rightLeg.eulerAngles.x = CGFloat(-amount)
        leftArm.eulerAngles.x = CGFloat(-amount * 0.65)
        rightArm.eulerAngles.x = CGFloat(amount * 0.65)
        if armsRaised {
            leftArm.eulerAngles.z = 2.45
            rightArm.eulerAngles.z = -2.45
        } else {
            leftArm.eulerAngles.z = 0
            rightArm.eulerAngles.z = 0
        }
    }

    func expression(_ value: String) {
        mouth.geometry = box(value == "surprised" ? 0.18 : 0.32, value == "surprised" ? 0.24 : 0.07, 0.035, NSColor(calibratedRed: 0.57, green: 0.16, blue: 0.16, alpha: 1)).geometry
    }
}

func material(_ color: NSColor, roughness: CGFloat = 0.82, emission: NSColor? = nil) -> SCNMaterial {
    let m = SCNMaterial()
    m.diffuse.contents = color
    m.roughness.contents = roughness
    m.lightingModel = .lambert
    if let emission { m.emission.contents = emission }
    return m
}

func box(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ color: NSColor) -> SCNNode {
    let g = SCNBox(width: x, height: y, length: z, chamferRadius: 0.06)
    g.materials = [material(color)]
    return SCNNode(geometry: g)
}

func sphere(_ radius: CGFloat, _ color: NSColor) -> SCNNode {
    let g = SCNSphere(radius: radius)
    g.segmentCount = 10
    g.materials = [material(color)]
    return SCNNode(geometry: g)
}

func makeShadow(color: NSColor, scale: Float = 1) -> SCNNode {
    let group = SCNNode()
    group.eulerAngles.x = -.pi / 2
    group.scale = SCNVector3(scale, scale, scale)
    let ink = material(color)
    let groundInk = material(NSColor(calibratedWhite: 0.055, alpha: 0.52))
    groundInk.lightingModel = .constant
    groundInk.writesToDepthBuffer = false
    let oval = SCNNode(geometry: SCNPlane(width: 2.35, height: 1.05))
    oval.geometry?.materials = [groundInk]
    oval.position.y = 0.62
    group.addChildNode(oval)
    let parts: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (0.4, 0.62, 0.03, 0, 0.92, 0),
        (0.38, 0.42, 0.03, 0, 1.45, 0),
        (0.15, 0.72, 0.03, -0.39, 0.94, 0),
        (0.15, 0.72, 0.03, 0.39, 0.94, 0),
        (0.17, 0.68, 0.03, -0.15, 0.3, 0),
        (0.17, 0.68, 0.03, 0.15, 0.3, 0)
    ]
    for (w, h, d, x, y, z) in parts {
        let node = SCNNode(geometry: SCNBox(width: w, height: h, length: d, chamferRadius: 0))
        node.geometry?.materials = [ink]
        node.position = SCNVector3(x, y, z)
        group.addChildNode(node)
    }
    group.position.y = 0.15
    return group
}

final class World {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    let sunlight = SCNLight()
    let green: PersonRig
    let dad: PersonRig
    let mom: PersonRig
    let mayor: PersonRig
    let neighbor: PersonRig
    let driver: PersonRig
    let kids: [PersonRig]
    let dadShadow: SCNNode
    let momShadow: SCNNode
    let mayorShadow: SCNNode
    let neighborShadow: SCNNode
    let bus = SCNNode()
    let rain = SCNNode()
    let sign = SCNNode()
    let lever = SCNNode()
    let barrier = SCNNode()
    let picnic = SCNNode()
    var hearts: [SCNNode] = []
    let footprints = SCNNode()

    init() {
        scene.background.contents = NSColor(calibratedRed: 0.46, green: 0.79, blue: 1, alpha: 1)
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = NSColor(calibratedWhite: 0.76, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let sun = sunlight
        sun.type = .directional
        sun.color = NSColor(calibratedRed: 1, green: 0.91, blue: 0.73, alpha: 1)
        sun.intensity = 900
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-0.88, 0.3, -0.45)
        scene.rootNode.addChildNode(sunNode)

        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 39
        cameraNode.camera?.wantsHDR = true
        cameraNode.camera?.bloomIntensity = 0.13
        cameraNode.camera?.bloomThreshold = 0.86
        scene.rootNode.addChildNode(cameraNode)

        green = PersonRig(name: "Green Hat Kid", shirt: color(0.27, 0.85, 0.12), pants: color(0.12, 0.13, 0.18), hair: color(0.22, 0.17, 0.13), hat: true, skin: color(0.96, 0.72, 0.49))
        dad = PersonRig(name: "Dad", shirt: color(0.08, 0.3, 0.93), pants: color(0.26, 0.29, 0.34), hair: color(0.25, 0.14, 0.09), skin: color(0.96, 0.72, 0.49))
        mom = PersonRig(name: "Mom", shirt: color(0.96, 0.39, 0.59), pants: color(0.87, 0.79, 0.74), hair: color(0.42, 0.17, 0.11), skin: color(1.0, 0.83, 0.65))
        mayor = PersonRig(name: "Mayor", shirt: color(0.09, 0.1, 0.17), pants: color(0.16, 0.17, 0.22), hair: color(0.2, 0.12, 0.08), skin: color(0.96, 0.72, 0.49))
        neighbor = PersonRig(name: "Neighbor", shirt: color(0.98, 0.61, 0.11), pants: color(0.18, 0.39, 0.65), hair: color(0.32, 0.2, 0.13), skin: color(0.68, 0.4, 0.24))
        driver = PersonRig(name: "Bus Driver", shirt: color(0.97, 0.56, 0.13), pants: color(0.08, 0.15, 0.34), hair: color(0.23, 0.15, 0.09), skin: color(0.63, 0.35, 0.2))
        driver.root.scale = SCNVector3(0.52, 0.52, 0.52)
        driver.shadow.scale = SCNVector3(0.52, 0.52, 0.52)
        kids = [
            PersonRig(name: "Kid One", shirt: color(0.95, 0.18, 0.3), pants: color(0.12, 0.2, 0.58), hair: color(0.2, 0.13, 0.08), skin: color(0.87, 0.56, 0.35)),
            PersonRig(name: "Kid Two", shirt: color(0.12, 0.7, 0.91), pants: color(0.35, 0.2, 0.62), hair: color(0.2, 0.14, 0.1), skin: color(0.96, 0.72, 0.49)),
            PersonRig(name: "Kid Three", shirt: color(0.98, 0.78, 0.12), pants: color(0.17, 0.4, 0.24), hair: color(0.28, 0.17, 0.1), skin: color(0.48, 0.27, 0.19))
        ]
        dadShadow = makeShadow(color: color(0.055, 0.07, 0.12, 0.8), scale: 1.2)
        momShadow = makeShadow(color: color(0.055, 0.07, 0.12, 0.8), scale: 1.0)
        mayorShadow = makeShadow(color: color(0.055, 0.07, 0.12, 0.8), scale: 1.25)
        neighborShadow = makeShadow(color: color(0.055, 0.07, 0.12, 0.8), scale: 1.1)
        for shadow in [dadShadow, momShadow, mayorShadow, neighborShadow] {
            scene.rootNode.addChildNode(shadow)
            shadow.isHidden = true
        }

        hearts = (0..<5).map { index in
            let heart = makeHeart()
            heart.position = SCNVector3(Float(index - 2) * 0.75, 4.8 + Float(index % 2) * 0.5, 0.6)
            scene.rootNode.addChildNode(heart)
            heart.isHidden = true
            return heart
        }

        buildTown()
        for person in [green, dad, mom, mayor, neighbor, driver] + kids {
            scene.rootNode.addChildNode(person.root)
            scene.rootNode.addChildNode(person.shadow)
        }
        buildBus()
        buildPicnic()
        buildCrossing()
        buildSign()
        buildRain()
        buildFootprints()
        setVisibility(false, for: [green, dad, mom, mayor, neighbor, driver] + kids)
    }

    func addBox(_ parent: SCNNode, _ size: V3, _ position: V3, _ tint: NSColor, name: String? = nil) -> SCNNode {
        let node = box(CGFloat(size.x), CGFloat(size.y), CGFloat(size.z), tint)
        node.position = position.scn
        node.name = name
        parent.addChildNode(node)
        return node
    }

    func buildTown() {
        let grass = color(0.25, 0.72, 0.28)
        addBox(scene.rootNode, V3(x: 45, y: 0.12, z: 32), V3(x: 0, y: -0.1, z: 0), grass)
        addBox(scene.rootNode, V3(x: 39, y: 0.11, z: 7.3), V3(x: 0, y: 0.015, z: 0), color(0.24, 0.27, 0.31))
        addBox(scene.rootNode, V3(x: 39, y: 0.12, z: 1.3), V3(x: 0, y: 0.06, z: 4.25), color(0.93, 0.87, 0.69))
        addBox(scene.rootNode, V3(x: 39, y: 0.12, z: 1.3), V3(x: 0, y: 0.06, z: -4.25), color(0.93, 0.87, 0.69))
        for x in stride(from: -3, through: 3, by: 1) {
            addBox(scene.rootNode, V3(x: 0.58, y: 0.035, z: 4.4), V3(x: Float(x) * 0.82, y: 0.13, z: 0), .white)
        }
        buildHouse(x: -10, z: -7, wall: color(1, 0.56, 0.4), roof: color(0.79, 0.2, 0.29))
        buildHouse(x: 9, z: -7.5, wall: color(0.99, 0.82, 0.27), roof: color(0.24, 0.53, 0.94))
        buildHouse(x: 2, z: -10, wall: color(0.56, 0.86, 0.98), roof: color(0.97, 0.44, 0.57))
        buildSchool()
        for x in [-15.0, -7.0, 7.0, 15.0] {
            buildTree(x: Float(x), z: -2.8)
        }
        for x in stride(from: -13.0, through: 13.0, by: 1.7) {
            let flower = sphere(0.12, [color(1, 0.38, 0.57), color(1, 0.84, 0.16), color(0.75, 0.43, 1)][Int(abs(x * 10)) % 3])
            flower.position = SCNVector3(x, 0.25, 5.2)
            scene.rootNode.addChildNode(flower)
        }
        for x in [-4.7, -3.4, -2.1, -0.8, 0.5, 1.8, 3.1, 4.4] {
            let center = SCNNode(geometry: SCNBox(width: 0.08, height: 0.04, length: 0.08, chamferRadius: 0))
            center.geometry?.firstMaterial?.diffuse.contents = color(0.96, 0.83, 0.42)
            center.position = SCNVector3(x, 0.2, 3.5)
            scene.rootNode.addChildNode(center)
        }
        let mailbox = SCNNode()
        mailbox.position = SCNVector3(-4.7, 0, 1.4)
        scene.rootNode.addChildNode(mailbox)
        addBox(mailbox, V3(x: 0.18, y: 1.5, z: 0.18), V3(x: 0, y: 0.75, z: 0), color(0.32, 0.38, 0.45))
        addBox(mailbox, V3(x: 0.95, y: 0.62, z: 0.66), V3(x: 0.15, y: 1.7, z: 0), color(0.22, 0.4, 0.88))
        let mailboxDoor = box(0.68, 0.4, 0.08, color(0.16, 0.31, 0.72))
        mailboxDoor.position = SCNVector3(0.15, 1.7, 0.37)
        mailbox.addChildNode(mailboxDoor)
        let flag = box(0.1, 0.55, 0.08, color(0.92, 0.15, 0.17))
        flag.position = SCNVector3(0.62, 1.94, 0.12)
        mailbox.addChildNode(flag)
        let dinnerTable = SCNNode()
        dinnerTable.position = SCNVector3(3.2, 0, -0.9)
        scene.rootNode.addChildNode(dinnerTable)
        addBox(dinnerTable, V3(x: 2.8, y: 0.2, z: 1.2), V3(x: 0, y: 1.0, z: 0), color(0.62, 0.35, 0.16))
        for x in [-1.0, 1.0] {
            addBox(dinnerTable, V3(x: 0.16, y: 1.0, z: 0.16), V3(x: Float(x), y: 0.5, z: 0), color(0.45, 0.25, 0.14))
        }
        let pot = SCNCylinder(radius: 0.48, height: 0.52)
        pot.firstMaterial?.diffuse.contents = color(0.75, 0.75, 0.81)
        let potNode = SCNNode(geometry: pot)
        potNode.position = SCNVector3(0.35, 1.35, 0)
        dinnerTable.addChildNode(potNode)
        let spoon = SCNCylinder(radius: 0.055, height: 1.05)
        spoon.firstMaterial?.diffuse.contents = color(0.86, 0.88, 0.92)
        let spoonNode = SCNNode(geometry: spoon)
        spoonNode.position = SCNVector3(-0.45, 1.36, 0.1)
        spoonNode.eulerAngles.z = .pi / 2
        dinnerTable.addChildNode(spoonNode)
        let picnicBasket = box(0.95, 0.6, 0.72, color(0.68, 0.43, 0.18))
        picnicBasket.position = SCNVector3(4.5, 0.4, -1.5)
        scene.rootNode.addChildNode(picnicBasket)
    }

    func buildHouse(x: Float, z: Float, wall: NSColor, roof: NSColor) {
        let house = SCNNode()
        house.position = SCNVector3(x, 0, z)
        scene.rootNode.addChildNode(house)
        addBox(house, V3(x: 6, y: 5.1, z: 3.6), V3(x: 0, y: 2.55, z: 0), wall)
        let roofNode = SCNNode(geometry: SCNPyramid(width: 6.8, height: 2.4, length: 4.1))
        roofNode.geometry?.firstMaterial?.diffuse.contents = roof
        roofNode.position = SCNVector3(0, 5.85, 0)
        house.addChildNode(roofNode)
        for xoff in [-1.75, 1.75] {
            let window = box(1.1, 1.2, 0.12, color(0.36, 0.82, 0.99))
            window.position = SCNVector3(Float(xoff), 3.1, 1.88)
            house.addChildNode(window)
            addBox(house, V3(x: 1.25, y: 0.12, z: 0.18), V3(x: Float(xoff), y: 3.1, z: 1.98), color(0.98, 0.94, 0.8))
        }
        addBox(house, V3(x: 1.25, y: 2.2, z: 0.16), V3(x: 0, y: 1.1, z: 1.9), color(0.45, 0.25, 0.16))
        let knob = sphere(0.08, color(1, 0.78, 0.12))
        knob.position = SCNVector3(0.42, 1.1, 2.02)
        house.addChildNode(knob)
        for side in [-1.0, 1.0] {
            let pane = box(0.07, 1.2, 0.13, color(0.98, 0.94, 0.8))
            pane.position = SCNVector3(Float(side) * 1.75, 3.1, 1.97)
            house.addChildNode(pane)
        }
    }

    func buildSchool() {
        let base = SCNNode()
        base.position = SCNVector3(0, 0, -13)
        scene.rootNode.addChildNode(base)
        addBox(base, V3(x: 10, y: 6.8, z: 4.4), V3(x: 0, y: 3.4, z: 0), color(1, 0.65, 0.23))
        addBox(base, V3(x: 11, y: 0.7, z: 4.9), V3(x: 0, y: 6.85, z: 0), color(0.84, 0.24, 0.32))
        addBox(base, V3(x: 2.2, y: 3.6, z: 0.15), V3(x: 0, y: 1.8, z: 2.25), color(0.38, 0.78, 0.97))
        for x in [-3.5, -1.7, 1.7, 3.5] {
            addBox(base, V3(x: 1.1, y: 1.1, z: 0.12), V3(x: Float(x), y: 4.6, z: 2.26), color(0.45, 0.85, 1))
        }
        addBox(base, V3(x: 12, y: 0.18, z: 0.28), V3(x: 0, y: 0.15, z: 3.0), color(0.91, 0.85, 0.66))
    }

    func buildTree(x: Float, z: Float) {
        let trunk = SCNCylinder(radius: 0.34, height: 2.3)
        trunk.firstMaterial?.diffuse.contents = color(0.39, 0.22, 0.12)
        let trunkNode = SCNNode(geometry: trunk)
        trunkNode.position = SCNVector3(x, 1.15, z)
        scene.rootNode.addChildNode(trunkNode)
        for (offset, radius, tint) in [(0.0, 1.35, color(0.14, 0.67, 0.26)), (-0.75, 0.9, color(0.2, 0.77, 0.3)), (0.72, 0.82, color(0.28, 0.82, 0.33))] {
            let crown = SCNSphere(radius: radius)
            crown.segmentCount = 12
            crown.firstMaterial?.diffuse.contents = tint
            let node = SCNNode(geometry: crown)
            node.position = SCNVector3(x + Float(offset), 2.9 + Float(offset * 0.15), z)
            scene.rootNode.addChildNode(node)
        }
    }

    func buildBus() {
        addBox(bus, V3(x: 4.2, y: 2.7, z: 2.4), V3(x: 0, y: 1.75, z: 0), color(1, 0.72, 0.08))
        addBox(bus, V3(x: 3.8, y: 1.0, z: 2.5), V3(x: -0.12, y: 2.55, z: 0), color(1, 0.75, 0.08))
        for x in [-1.32, -0.25, 0.82, 1.74] {
            addBox(bus, V3(x: 0.78, y: 0.82, z: 0.11), V3(x: Float(x), y: 2.05, z: 1.23), color(0.3, 0.75, 0.96))
        }
        for x in [-1.55, 1.45] {
            let wheel = SCNCylinder(radius: 0.49, height: 0.24)
            wheel.firstMaterial?.diffuse.contents = color(0.08, 0.1, 0.14)
            let node = SCNNode(geometry: wheel)
            node.eulerAngles.z = .pi / 2
            node.position = SCNVector3(Float(x), 0.62, 1.12)
            bus.addChildNode(node)
            let hub = sphere(0.18, color(0.59, 0.63, 0.69))
            hub.position = SCNVector3(Float(x), 0.62, 1.25)
            bus.addChildNode(hub)
            let farWheel = SCNNode(geometry: wheel.copy() as? SCNGeometry)
            farWheel.eulerAngles.z = .pi / 2
            farWheel.position = SCNVector3(Float(x), 0.62, -1.12)
            bus.addChildNode(farWheel)
        }
        let headlight = box(0.2, 0.3, 0.12, color(1, 0.98, 0.66))
        headlight.position = SCNVector3(-2.12, 1.35, 0.85)
        bus.addChildNode(headlight)
        bus.isHidden = true
        scene.rootNode.addChildNode(bus)
    }

    func buildPicnic() {
        picnic.position = SCNVector3(5, 0, -1.5)
        scene.rootNode.addChildNode(picnic)
        addBox(picnic, V3(x: 3.2, y: 0.25, z: 1.5), V3(x: 0, y: 1.55, z: 0), color(0.64, 0.36, 0.16))
        for x in [-1.2, 1.2] {
            addBox(picnic, V3(x: 0.18, y: 1.5, z: 0.18), V3(x: Float(x), y: 0.8, z: 0), color(0.48, 0.28, 0.14))
        }
        for z in [-1.1, 1.1] {
            addBox(picnic, V3(x: 3.3, y: 0.16, z: 0.18), V3(x: 0, y: 0.9, z: Float(z)), color(0.48, 0.28, 0.14))
        }
        let plate = SCNCylinder(radius: 0.48, height: 0.08)
        plate.firstMaterial?.diffuse.contents = color(0.97, 0.95, 0.85)
        let plateNode = SCNNode(geometry: plate)
        plateNode.position = SCNVector3(0.6, 1.72, 0)
        picnic.addChildNode(plateNode)
        addBox(picnic, V3(x: 0.8, y: 0.18, z: 0.36), V3(x: -0.7, y: 1.78, z: 0.1), color(0.96, 0.78, 0.42))
        for index in 0..<18 {
            let ant = sphere(0.07, color(0.1, 0.1, 0.12))
            ant.position = SCNVector3(Float(index % 6) * 0.34 - 0.85, 1.78, Float(index / 6) * 0.35 - 0.45)
            picnic.addChildNode(ant)
            ant.isHidden = true
        }
        picnic.isHidden = true
    }

    func buildCrossing() {
        let post = box(0.3, 2.7, 0.3, color(0.75, 0.16, 0.17))
        post.position = SCNVector3(1.8, 1.35, 2.65)
        lever.addChildNode(post)
        let handle = box(0.26, 1.0, 0.26, color(0.95, 0.16, 0.13))
        handle.position = SCNVector3(0, 2.0, 0)
        lever.addChildNode(handle)
        lever.position = SCNVector3(0, 0, 0)
        scene.rootNode.addChildNode(lever)
        let pivot = SCNNode()
        pivot.position = SCNVector3(0.4, 3.5, 0)
        barrier.addChildNode(pivot)
        let arm = box(0.2, 7.0, 0.2, color(0.97, 0.95, 0.84))
        arm.position.y = -3.5
        pivot.addChildNode(arm)
        for z in stride(from: -3.0, through: 3.0, by: 0.8) {
            let stripe = box(0.2, 0.08, 0.42, color(0.93, 0.12, 0.15))
            stripe.position = SCNVector3(0, -3.5, z)
            pivot.addChildNode(stripe)
        }
        barrier.position = SCNVector3(0, 0, 0)
        barrier.name = "BarrierPivot"
        scene.rootNode.addChildNode(barrier)
        barrier.isHidden = true
    }

    func buildSign() {
        sign.position = SCNVector3(-3.2, 0, -0.5)
        scene.rootNode.addChildNode(sign)
        let pole = SCNCylinder(radius: 0.12, height: 3.4)
        pole.firstMaterial?.diffuse.contents = color(0.62, 0.4, 0.24)
        let poleNode = SCNNode(geometry: pole)
        poleNode.position.y = 1.7
        sign.addChildNode(poleNode)
        let blank = box(1.8, 1.2, 0.18, color(0.98, 0.72, 0.19))
        blank.position.y = 3.0
        sign.addChildNode(blank)
        sign.isHidden = false
    }

    func buildRain() {
        for i in 0..<90 {
            let drop = SCNCylinder(radius: 0.015, height: 0.36)
            drop.firstMaterial?.diffuse.contents = color(0.68, 0.85, 1.0, 0.62)
            drop.firstMaterial?.emission.contents = color(0.2, 0.35, 0.5, 0.25)
            let node = SCNNode(geometry: drop)
            node.name = "rain\(i)"
            rain.addChildNode(node)
        }
        rain.isHidden = true
        scene.rootNode.addChildNode(rain)
    }

    func buildFootprints() {
        for i in 0..<6 {
            let print = SCNNode(geometry: SCNBox(width: 0.22, height: 0.025, length: 0.42, chamferRadius: 0.09))
            print.geometry?.firstMaterial?.diffuse.contents = color(0.63, 0.49, 0.32, 0.85)
            print.position = SCNVector3(Float(i % 2 == 0 ? -0.13 : 0.13), 0.15, Float(i) * 0.72 + 0.8)
            footprints.addChildNode(print)
        }
        footprints.position = SCNVector3(0, 0, 0)
        scene.rootNode.addChildNode(footprints)
        footprints.isHidden = true
    }

    func makeHeart() -> SCNNode {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: 0, y: -0.45))
        path.curve(to: NSPoint(x: -0.62, y: 0.15), controlPoint1: NSPoint(x: -0.34, y: -0.12), controlPoint2: NSPoint(x: -0.74, y: 0.5))
        path.curve(to: NSPoint(x: 0, y: 0.16), controlPoint1: NSPoint(x: -0.52, y: 0.58), controlPoint2: NSPoint(x: -0.18, y: 0.56))
        path.curve(to: NSPoint(x: 0.62, y: 0.15), controlPoint1: NSPoint(x: 0.18, y: 0.56), controlPoint2: NSPoint(x: 0.52, y: 0.58))
        path.curve(to: NSPoint(x: 0, y: -0.45), controlPoint1: NSPoint(x: 0.74, y: 0.5), controlPoint2: NSPoint(x: 0.34, y: -0.12))
        path.close()
        let geometry = SCNShape(path: path, extrusionDepth: 0.07)
        geometry.firstMaterial?.diffuse.contents = color(1, 0.2, 0.35)
        return SCNNode(geometry: geometry)
    }

    func setVisibility(_ visible: Bool, for people: [PersonRig]) {
        for person in people {
            person.root.isHidden = !visible
            person.shadow.isHidden = !visible
        }
    }

    func update(time: Double, episode: Episode) {
        guard episode.clips.count > 0 else { return }
        let clipIndex = min(Int(time / 10), episode.clips.count - 1)
        let clip = episode.clips[clipIndex]
        let local = max(0, min(10, time - Double(clip.number - 1) * 10))
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        SCNTransaction.disableActions = true

        setVisibility(false, for: [green, dad, mom, mayor, neighbor, driver] + kids)
        dadShadow.isHidden = true
        momShadow.isHidden = true
        mayorShadow.isHidden = true
        neighborShadow.isHidden = true
        picnic.isHidden = clip.number != 2
        bus.isHidden = clip.number != 4 && clip.number != 5 && clip.number != 6
        lever.isHidden = clip.number != 5
        rain.isHidden = clip.number != 4 && clip.number != 5
        barrier.isHidden = clip.number < 5
        footprints.isHidden = clip.number != 6
        for heart in hearts { heart.isHidden = clip.number != 6 || local > 2.2 }
        if clip.number == 4 || clip.number == 5 {
            scene.background.contents = color(0.3, 0.4, 0.54)
            sunlight.color = color(0.62, 0.72, 0.91)
            sunlight.intensity = 520
        } else if clip.number == 6 {
            scene.background.contents = color(0.98, 0.62, 0.39)
            sunlight.color = color(1.0, 0.71, 0.44)
            sunlight.intensity = 780
        } else {
            scene.background.contents = color(0.46, 0.79, 1.0)
            sunlight.color = color(1, 0.91, 0.73)
            sunlight.intensity = 900
        }

        switch clip.number {
        case 1:
            dad.setPosition(-4.2, 0.8)
            mom.setPosition(3.2, -1.1)
            green.setPosition(0.6, 1.1)
            kids[0].setPosition(-1.9, 2.2)
            dad.root.isHidden = false
            mom.root.isHidden = false
            green.root.isHidden = false
            kids[0].root.isHidden = false
            dad.shadow.isHidden = local >= 1.5
            mom.shadow.isHidden = local >= 5.5
            kids[0].shadow.isHidden = false
            dadShadow.isHidden = local < 1.5
            dadShadow.position = SCNVector3(-7.0 + Float(min(1, max(0, (local - 1.5) / 2))) * 2.6, 0.15, 1.2)
            momShadow.isHidden = local < 5.5
            momShadow.position = SCNVector3(3.0 + Float(max(0, local - 5.5)) * 0.55, 0.15, -0.5)
            dad.walk(local > 3.5 ? 0.25 : 0)
            green.walk(local > 7.5 ? 0.2 : 0)
            green.expression(local > 7.5 ? "surprised" : "neutral")
            mom.walk(local > 5.5 ? 0.2 : 0)
        case 2:
            mayor.setPosition(-2.7, 0.6)
            neighbor.setPosition(5.5, -1.0)
            green.setPosition(-0.2 + Float(min(1, local / 5.5)) * 0.5, 0.9)
            mayor.root.isHidden = false
            neighbor.root.isHidden = false
            green.root.isHidden = false
            let schoolRun = Float(max(0, min(1, (local - 2.0) / 2.0)))
            for (index, kid) in kids.enumerated() {
                kid.setPosition(-1.0 + Float(index) * 1.0, -2.8 - schoolRun * 9.5)
                kid.root.isHidden = false
                kid.shadow.isHidden = false
                kid.shadow.position = SCNVector3(kid.root.position.x, 0.15, kid.root.position.z - 1.6)
                kid.walk(local < 5 ? 0.75 : 0.2)
            }
            mayor.shadow.isHidden = true
            neighbor.shadow.isHidden = local >= 5.5
            mayorShadow.isHidden = local > 2.0
            mayorShadow.position = SCNVector3(-3.8 + Float(min(2.0, local)) * 1.1, 0.15, 0.3)
            neighborShadow.isHidden = local < 5.5
            neighborShadow.position = SCNVector3(5.0, 0.15, -0.8)
            green.walk(0.22)
            for ant in picnic.childNodes.filter({ $0.geometry is SCNSphere }) {
                ant.isHidden = local < 7.5
            }
            if let plate = picnic.childNodes.first(where: { $0.geometry is SCNCylinder }) {
                plate.eulerAngles.y = local > 5.5 ? CGFloat(local - 5.5) * 2.4 : 0
            }
        case 3:
            green.setPosition(local >= 6.0 ? 0.8 : 0, 0.6)
            green.root.isHidden = false
            green.shadow.isHidden = true
            green.walk(local < 1.8 ? 0.15 : 0)
            green.expression(local > 3.8 ? "surprised" : "neutral")
            let passing = Float(sin(local * 1.3)) * 0.5
            for (index, kid) in kids.enumerated() {
                let x: Float = [-4.4, 4.8, -6.3][index]
                kid.setPosition(x + passing, -1.4)
                kid.root.isHidden = false
                kid.shadow.isHidden = false
                kid.walk(0.48)
            }
            sign.eulerAngles.z = local > 6.0 ? CGFloat(min(1, (local - 6.0) / 2.0)) * 0.78 : 0
            if local >= 6.0 {
                kids[0].shadow.position = SCNVector3(-3.1, 0.15, -0.4)
            }
        case 4:
            green.setPosition(-2.8 + Float(min(1, local / 3)) * 0.8, 0.8)
            green.root.isHidden = false
            green.shadow.isHidden = true
            green.walk(local < 2.8 ? 0.5 : 0)
            mayor.setPosition(-1.2, -0.4)
            mayor.root.isHidden = local >= 4
            mayor.walk(0, armsRaised: local >= 4)
            mayor.expression(local >= 4 ? "surprised" : "neutral")
            mayorShadow.isHidden = local < 8
            mayorShadow.position = SCNVector3(-1.2, 0.15, -0.2)
            for kid in kids {
                kid.setPosition(-0.7 + Float(kids.firstIndex(where: { $0 === kid }) ?? 0) * 1.0, 2.3)
                kid.root.isHidden = local > 2.4
                kid.shadow.isHidden = local > 2.4
                kid.walk(0.5)
            }
            bus.isHidden = local < 6
            bus.position = SCNVector3(11.0 - Float(max(0, local - 6.0)) * 2.1, 0, 0)
            driver.setPosition(Float(bus.position.x) - 1.0, 1.3)
            driver.root.position.y = 0.05
            driver.root.position.z = 1.25
            driver.root.isHidden = local < 6
            driver.shadow.isHidden = true
            for node in rain.childNodes {
                let seed = Float((node.name?.dropFirst(4).description).flatMap(Int.init) ?? 0)
                node.position = SCNVector3((seed.truncatingRemainder(dividingBy: 18)) - 9, 8 - Float((local * 5 + Double(seed)) .truncatingRemainder(dividingBy: 14)), Float((seed * 7).truncatingRemainder(dividingBy: 12)) - 6)
            }
        case 5:
            green.setPosition(local < 3.5 ? -2.8 : -2.8 + Float(min(1, (local - 3.5) / 2)) * 4.2, 1.0)
            green.root.isHidden = false
            green.shadow.isHidden = true
            green.walk(local >= 3.5 && local < 5.5 ? 0.9 : 0, armsRaised: local >= 5.5 && local < 7.4)
            green.expression("surprised")
            mayor.setPosition(-1.4, -0.5)
            mayor.root.isHidden = false
            mayor.shadow.isHidden = true
            mayorShadow.isHidden = false
            mayorShadow.position = SCNVector3(-1.4 - Float(local) * 0.25, 0.15, -0.1 + Float(local) * 0.08)
            mayorShadow.eulerAngles.y = CGFloat.pi + CGFloat(local) * 0.45
            bus.isHidden = false
            bus.position = SCNVector3(local < 7.5 ? 2.6 - Float(local) * 0.06 : 2.15, 0, 0)
            driver.setPosition(Float(bus.position.x) - 1.0, 1.3)
            driver.root.position.y = 0.05
            driver.root.position.z = 1.25
            driver.root.isHidden = false
            barrier.isHidden = false
            if let pivot = barrier.childNodes.first {
                pivot.eulerAngles.x = local < 7.5 ? 0 : .pi / 2
            }
            for node in rain.childNodes {
                let seed = Float((node.name?.dropFirst(4).description).flatMap(Int.init) ?? 0)
                node.position = SCNVector3((seed.truncatingRemainder(dividingBy: 18)) - 9, 8 - Float((local * 5 + Double(seed)) .truncatingRemainder(dividingBy: 14)), Float((seed * 7).truncatingRemainder(dividingBy: 12)) - 6)
            }
        default:
            green.setPosition(0, 0.7)
            green.root.isHidden = false
            green.shadow.isHidden = true
            bus.position = SCNVector3(8.0, 0, -1.4)
            mayor.setPosition(-3.2, 0.4)
            mayor.root.isHidden = false
            mayor.shadow.isHidden = false
            neighbor.setPosition(3.1, -0.4)
            neighbor.root.isHidden = false
            neighbor.shadow.isHidden = false
            driver.setPosition(Float(bus.position.x) + 0.65, -1.35)
            driver.root.position.z = 1.25
            driver.root.isHidden = false
            driver.shadow.isHidden = false
            for (index, kid) in kids.enumerated() {
                kid.setPosition(Float(index - 1) * 2.2, -1.8)
                kid.root.isHidden = false
                kid.shadow.isHidden = false
                kid.walk(local < 2 ? 0.55 : 0)
                kid.leftArm.eulerAngles.z = local < 2 ? 2.3 : 0
            }
            mayor.walk(0, armsRaised: local < 1.5)
            driver.walk(0, armsRaised: local < 1.5)
            green.expression("happy")
            greenShadowReveal(local: local)
        }

        let shot = clip.shots.first(where: { local >= $0.start && local < $0.end }) ?? clip.shots.last!
        updateCamera(shot: shot, local: local)
        SCNTransaction.commit()
    }

    func greenShadowReveal(local: Double) {
        let shadow = green.shadow
        shadow.isHidden = local < 2.0
        let gold = material(color(1, 0.72, 0.12, 0.88), emission: color(0.95, 0.53, 0.08, 0.35))
        for part in shadow.childNodes { part.geometry?.materials = [gold] }
        shadow.position = SCNVector3(0, 0.15, Float(0.5 + max(0, local - 2.0) * 0.45))
        shadow.eulerAngles.y = .pi
        for heart in hearts {
            heart.position.y = CGFloat(4.0 + (local * 0.55).truncatingRemainder(dividingBy: 2.2))
        }
    }

    func updateCamera(shot: Shot, local: Double) {
        let duration = max(0.001, shot.end - shot.start)
        let u = Float(max(0, min(1, (local - shot.start) / duration)))
        var target = V3(x: Float(shot.focus[0]), y: Float(shot.focus[1]), z: Float(shot.focus[2]))
        var distance: Float
        switch shot.framing {
        case "wide": distance = 33
        case "close": distance = 7.5
        case "low": distance = 10
        case "overhead": distance = 10
        default: distance = 12.5
        }
        if let shotDistance = shot.distance {
            distance = Float(shotDistance)
        }
        if shot.move == "push" {
            distance *= 1.12 - 0.12 * u
        } else if shot.move == "punch" {
            let zoom = u < 0.25 ? 1.5 - 0.5 * (u / 0.25) : 1.0
            distance *= zoom
        }
        var xOffset: Float = 0
        var zOffset: Float = 0
        if shot.move == "trackRight" { xOffset = (u - 0.5) * 3.2 }
        if shot.move == "trackLeft" { xOffset = (0.5 - u) * 3.2 }
        if shot.move == "trackFast" { xOffset = (0.5 - u) * 8.0 }
        if shot.framing == "overhead" || shot.move == "overheadPush" {
            let rise: Float = shot.move == "overheadPush" ? 12.5 - u * 2.2 : 14
            cameraNode.position = SCNVector3(target.x, target.y + rise, target.z + 0.35)
            cameraNode.look(at: target.scn, up: SCNVector3(0, 0, -1), localFront: SCNVector3(0, 0, -1))
            return
        }
        if shot.move == "trackFast" { zOffset = -0.7 }
        if shot.framing == "low" {
            target.y += 0.7
            cameraNode.position = SCNVector3(target.x + xOffset, target.y + 2.2, target.z + distance)
        } else {
            cameraNode.position = SCNVector3(target.x + xOffset, target.y + 3.8, target.z + distance + zOffset)
        }
        cameraNode.look(at: target.scn, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
    }
}

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(calibratedRed: r, green: g, blue: b, alpha: a)
}

struct Options {
    var storyboard = "VideoProject/storyboard.json"
    var output = "VideoProject/output/The-Town-Where-Shadows-Run-Late.mp4"
    var still: Double?
    var seconds: Double?
    var width: Int?
    var height: Int?
    var fps: Int?
    var voice: String?

    init(arguments: [String]) throws {
        var index = 1
        while index < arguments.count {
            let key = arguments[index]
            guard index + 1 < arguments.count else { throw RenderError.argument("Missing value for \(key)") }
            let value = arguments[index + 1]
            switch key {
            case "--storyboard": storyboard = value
            case "--output": output = value
            case "--still": still = Double(value)
            case "--seconds": seconds = Double(value)
            case "--width": width = Int(value)
            case "--height": height = Int(value)
            case "--fps": fps = Int(value)
            case "--voice": voice = value
            default: throw RenderError.argument("Unknown option \(key)")
            }
            index += 2
        }
    }
}

enum RenderError: Error, CustomStringConvertible {
    case argument(String)
    case failed(String)

    var description: String {
        switch self {
        case .argument(let text), .failed(let text): return text
        }
    }
}

func pixelBuffer(from image: CGImage, width: Int, height: Int, pool: CVPixelBufferPool) throws -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let result = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer)
    guard result == kCVReturnSuccess, let pixelBuffer = buffer else {
        throw RenderError.failed("Could not allocate a video frame (CoreVideo \(result)).")
    }
    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(pixelBuffer),
          let context = CGContext(
            data: base,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Little.union(CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue)).rawValue
          ) else {
        throw RenderError.failed("Could not draw a frame into the video buffer.")
    }
    context.interpolationQuality = .high
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    return pixelBuffer
}

func cgImage(from image: NSImage) -> CGImage? {
    var rect = CGRect(origin: .zero, size: image.size)
    return image.cgImage(forProposedRect: &rect, context: nil, hints: nil)
}

func renderStill(world: World, time: Double, width: Int, height: Int, episode: Episode, output: URL) throws {
    world.update(time: time, episode: episode)
    let renderer = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil)
    renderer.scene = world.scene
    let snapshot = renderer.snapshot(atTime: time, with: CGSize(width: width, height: height), antialiasingMode: .multisampling4X)
    guard let image = cgImage(from: snapshot) else {
        throw RenderError.failed("SceneKit could not capture a still frame.")
    }
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let data = bitmap.representation(using: NSBitmapImageRep.FileType.png, properties: [:]) else {
        throw RenderError.failed("Could not encode the still frame.")
    }
    try FileManager.default.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: output)
    print("Wrote still: \(output.path)")
}

func writeVideo(episode: Episode, options: Options, world: World, output: URL) throws {
    let width = options.width ?? episode.width
    let height = options.height ?? episode.height
    let fps = options.fps ?? episode.fps
    let duration = min(Double(episode.durationSeconds), options.seconds ?? Double(episode.durationSeconds))
    guard width > 0, height > 0, fps > 0, duration > 0 else {
        throw RenderError.argument("Width, height, fps, and duration must be positive.")
    }
    let frameCount = Int((duration * Double(fps)).rounded(.down))
    try FileManager.default.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)
    if FileManager.default.fileExists(atPath: output.path) {
        try FileManager.default.removeItem(at: output)
    }

    let temporaryVideo = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
    defer { try? FileManager.default.removeItem(at: temporaryVideo) }
    let writer = try AVAssetWriter(outputURL: temporaryVideo, fileType: .mov)
    let settings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: width >= 1080 ? 7_000_000 : 3_000_000,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
            AVVideoMaxKeyFrameIntervalKey: fps
        ]
    ]
    let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
    input.expectsMediaDataInRealTime = false
    let pixelAttributes: [String: Any] = [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height,
        kCVPixelBufferCGImageCompatibilityKey as String: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
    ]
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: pixelAttributes)
    guard writer.canAdd(input) else { throw RenderError.failed("AVFoundation cannot add the H.264 video track.") }
    writer.add(input)
    guard writer.startWriting() else { throw RenderError.failed(writer.error?.localizedDescription ?? "AVFoundation failed to start video writing.") }
    writer.startSession(atSourceTime: .zero)

    let renderer = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil)
    renderer.scene = world.scene
    for frame in 0..<frameCount {
        let time = Double(frame) / Double(fps)
        world.update(time: time, episode: episode)
        let snapshot = renderer.snapshot(atTime: time, with: CGSize(width: width, height: height), antialiasingMode: .multisampling4X)
        guard let image = cgImage(from: snapshot),
              let pool = adaptor.pixelBufferPool else {
            writer.cancelWriting()
            throw RenderError.failed("SceneKit could not render frame \(frame).")
        }
        let buffer = try pixelBuffer(from: image, width: width, height: height, pool: pool)
        while !input.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.002)
        }
        let presentationTime = CMTime(value: Int64(frame), timescale: Int32(fps))
        guard adaptor.append(buffer, withPresentationTime: presentationTime) else {
            writer.cancelWriting()
            throw RenderError.failed(writer.error?.localizedDescription ?? "Failed to write video frame \(frame).")
        }
        if frame % max(1, fps * 5) == 0 {
            print(String(format: "Rendered %d/%d frames (%.1f s)", frame, frameCount, time))
        }
    }
    input.markAsFinished()
    let finished = DispatchSemaphore(value: 0)
    writer.finishWriting { finished.signal() }
    finished.wait()
    guard writer.status == .completed else {
        throw RenderError.failed(writer.error?.localizedDescription ?? "AVFoundation did not finish the video.")
    }
    print("Rendered silent video: \(temporaryVideo.path)")
    try addAudio(
        episode: episode,
        voice: options.voice ?? episode.narratorVoice,
        rate: episode.narrationRate,
        videoURL: temporaryVideo,
        outputURL: output,
        expectedDuration: duration,
        expectedWidth: width,
        expectedHeight: height,
        expectedFPS: fps
    )
}

func renderNarration(_ line: String, voice: String, rate: Int, output: URL) throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/say")
    process.arguments = ["-v", voice, "-r", String(rate), "-o", output.path, line]
    let errorPipe = Pipe()
    process.standardError = errorPipe
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        let text = String(data: errorPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? "macOS speech synthesis failed."
        throw RenderError.failed(text)
    }
}

func addAudio(
    episode: Episode,
    voice: String,
    rate: Int,
    videoURL: URL,
    outputURL: URL,
    expectedDuration: Double,
    expectedWidth: Int,
    expectedHeight: Int,
    expectedFPS: Int
) throws {
    let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("town-video-" + UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: scratch) }
    var voiceFiles: [URL] = []
    for clip in episode.clips {
        let path = scratch.appendingPathComponent(String(format: "voice-%02d.aiff", clip.number))
        try renderNarration(clip.narration, voice: voice, rate: rate, output: path)
        voiceFiles.append(path)
    }
    let effectsURL = scratch.appendingPathComponent("foley.wav")
    try writeSoundEffects(duration: Double(episode.durationSeconds), output: effectsURL)

    let composition = AVMutableComposition()
    guard let voiceTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid),
          let effectsTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        throw RenderError.failed("Could not create audio tracks.")
    }
    for (index, url) in voiceFiles.enumerated() {
        let asset = AVURLAsset(url: url)
        guard let source = asset.tracks(withMediaType: .audio).first else {
            throw RenderError.failed("The synthesized narration has no audio track.")
        }
        let start = CMTime(seconds: Double(index) * 10, preferredTimescale: 600)
        let range = CMTimeRange(start: .zero, duration: asset.duration)
        if CMTimeGetSeconds(asset.duration) > 9.8 {
            throw RenderError.failed("Narration clip \(index + 1) exceeds its 10-second slot; lower narrationRate in the storyboard.")
        }
        try voiceTrack.insertTimeRange(range, of: source, at: start)
    }
    let effectsAsset = AVURLAsset(url: effectsURL)
    guard let effectsSource = effectsAsset.tracks(withMediaType: .audio).first else {
        throw RenderError.failed("The generated sound-effects track could not be read.")
    }
    try effectsTrack.insertTimeRange(CMTimeRange(start: .zero, duration: effectsAsset.duration), of: effectsSource, at: .zero)

    let videoAsset = AVURLAsset(url: videoURL)
    let finalComposition = AVMutableComposition()
    guard let videoSource = videoAsset.tracks(withMediaType: .video).first,
          let destinationVideo = finalComposition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
          let destinationVoice = finalComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid),
          let destinationFX = finalComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        throw RenderError.failed("Could not assemble the video and sound.")
    }
    let videoDuration = videoAsset.duration
    try destinationVideo.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: videoSource, at: .zero)
    let audioDuration = CMTime(seconds: min(Double(episode.durationSeconds), CMTimeGetSeconds(videoDuration)), preferredTimescale: 600)
    try destinationVoice.insertTimeRange(CMTimeRange(start: .zero, duration: audioDuration), of: voiceTrack, at: .zero)
    try destinationFX.insertTimeRange(CMTimeRange(start: .zero, duration: audioDuration), of: effectsTrack, at: .zero)
    let finalMix = AVMutableAudioMix()
    let finalVoiceParams = AVMutableAudioMixInputParameters(track: destinationVoice)
    finalVoiceParams.setVolume(0.88, at: .zero)
    let finalFXParams = AVMutableAudioMixInputParameters(track: destinationFX)
    finalFXParams.setVolume(0.42, at: .zero)
    finalMix.inputParameters = [finalVoiceParams, finalFXParams]
    guard let export = AVAssetExportSession(asset: finalComposition, presetName: AVAssetExportPresetHighestQuality) else {
        throw RenderError.failed("AVFoundation could not create the final MP4 export.")
    }
    export.outputURL = outputURL
    export.outputFileType = .mp4
    export.audioMix = finalMix
    export.shouldOptimizeForNetworkUse = true
    let semaphore = DispatchSemaphore(value: 0)
    export.exportAsynchronously { semaphore.signal() }
    semaphore.wait()
    guard export.status == .completed else {
        throw RenderError.failed(export.error?.localizedDescription ?? "AVFoundation did not finish MP4 export.")
    }
    try verifyMovie(
        outputURL,
        expectedDuration: expectedDuration,
        expectedWidth: expectedWidth,
        expectedHeight: expectedHeight,
        expectedFPS: expectedFPS
    )
    print("Wrote narrated MP4: \(outputURL.path)")
}

func verifyMovie(_ url: URL, expectedDuration: Double, expectedWidth: Int, expectedHeight: Int, expectedFPS: Int) throws {
    let asset = AVURLAsset(url: url)
    guard let video = asset.tracks(withMediaType: .video).first,
          !asset.tracks(withMediaType: .audio).isEmpty else {
        throw RenderError.failed("The exported MP4 is missing its video or audio track.")
    }
    let orientedSize = video.naturalSize.applying(video.preferredTransform)
    let width = Int(abs(orientedSize.width).rounded())
    let height = Int(abs(orientedSize.height).rounded())
    let duration = CMTimeGetSeconds(asset.duration)
    let fps = Double(video.nominalFrameRate)
    guard width == expectedWidth, height == expectedHeight else {
        throw RenderError.failed("Exported dimensions are \(width)x\(height), expected \(expectedWidth)x\(expectedHeight).")
    }
    guard abs(duration - expectedDuration) < 0.12 else {
        throw RenderError.failed(String(format: "Exported duration is %.3f s, expected %.3f s.", duration, expectedDuration))
    }
    guard abs(fps - Double(expectedFPS)) < 0.5 else {
        throw RenderError.failed("Exported frame rate is \(fps), expected \(expectedFPS) fps.")
    }
    print(String(format: "Verified MP4: %dx%d, %.0f fps, %.2f s, audio present", width, height, fps, duration))
}

func writeSoundEffects(duration: Double, output: URL) throws {
    let sampleRate = 48_000
    let frameCount = Int(duration * Double(sampleRate))
    var samples = [Float](repeating: 0, count: frameCount)
    func addTone(start: Double, length: Double, low: Double, high: Double, level: Float, noise: Bool = false) {
        let first = max(0, Int(start * Double(sampleRate)))
        let count = min(Int(length * Double(sampleRate)), frameCount - first)
        guard count > 0 else { return }
        for offset in 0..<count {
            let t = Double(offset) / Double(sampleRate)
            let u = Double(offset) / Double(max(1, count))
            let fade = Float(min(1, u * 18) * min(1, (1 - u) * 12))
            let frequency = low + (high - low) * u
            let tone = Float(sin(2 * Double.pi * frequency * t)) * (noise ? 0.25 : 1)
            let phase = sin(Double(first + offset) * 12.9898 + 78.233) * 43_758.5453
            let hiss = noise ? Float((phase - floor(phase)) * 2 - 1) * 0.78 : 0
            samples[first + offset] += (tone + hiss) * level * fade
        }
    }
    func click(_ time: Double, _ length: Double = 0.16, _ pitch: Double = 1200, _ level: Float = 0.19) {
        addTone(start: time, length: length, low: pitch, high: pitch * 0.58, level: level)
    }
    addTone(start: 30, length: 20, low: 190, high: 90, level: 0.025, noise: true)
    addTone(start: 31, length: 19, low: 76, high: 48, level: 0.04)
    click(1.65, 0.24, 1400, 0.22)
    click(3.72, 0.19, 1100, 0.18)
    click(5.82, 0.13, 1900, 0.12)
    click(7.7, 0.25, 720, 0.16)
    click(12.1, 0.48, 980, 0.19)
    for time in stride(from: 10.1, through: 19.0, by: 0.48) {
        addTone(start: time, length: 0.11, low: 105, high: 72, level: 0.035)
    }
    click(16.0, 0.35, 480, 0.14)
    for time in stride(from: 17.5, through: 19.2, by: 0.22) {
        click(time, 0.055, 1700, 0.055)
    }
    click(26.4, 0.75, 140, 0.12)
    click(30.0, 0.28, 240, 0.13)
    addTone(start: 36.2, length: 2.9, low: 115, high: 42, level: 0.07, noise: true)
    addTone(start: 39.5, length: 4.5, low: 300, high: 180, level: 0.075, noise: true)
    click(45.75, 0.3, 720, 0.25)
    addTone(start: 47.65, length: 1.35, low: 420, high: 62, level: 0.2, noise: true)
    for time in stride(from: 50.1, through: 51.8, by: 0.12) {
        addTone(start: time, length: 0.09, low: 520, high: 250, level: 0.075, noise: true)
    }
    addTone(start: 52.15, length: 0.38, low: 850, high: 330, level: 0.16)
    for (offset, pitch) in [(53.9, 1500.0), (54.25, 1850), (54.6, 2200), (55.0, 1300)] {
        click(offset, 0.24, pitch, 0.12)
    }

    var data = Data()
    data.reserveCapacity(44 + frameCount * 2)
    func put<T: FixedWidthInteger>(_ value: T, into data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }
    data.append(contentsOf: Array("RIFF".utf8))
    put(UInt32(36 + frameCount * 2), into: &data)
    data.append(contentsOf: Array("WAVEfmt ".utf8))
    put(UInt32(16), into: &data)
    put(UInt16(1), into: &data)
    put(UInt16(1), into: &data)
    put(UInt32(sampleRate), into: &data)
    put(UInt32(sampleRate * 2), into: &data)
    put(UInt16(2), into: &data)
    put(UInt16(16), into: &data)
    data.append(contentsOf: Array("data".utf8))
    put(UInt32(frameCount * 2), into: &data)
    for value in samples {
        let limited = max(-0.98, min(0.98, value))
        put(Int16(limited * Float(Int16.max)), into: &data)
    }
    try data.write(to: output)
}

do {
    let options = try Options(arguments: CommandLine.arguments)
    let storyboardURL = URL(fileURLWithPath: options.storyboard)
    let data = try Data(contentsOf: storyboardURL)
    let episode = try JSONDecoder().decode(Episode.self, from: data)
    let world = World()
    if let time = options.still {
        let output = URL(fileURLWithPath: options.output)
        try renderStill(world: world, time: time, width: options.width ?? episode.width, height: options.height ?? episode.height, episode: episode, output: output)
    } else {
        let output = URL(fileURLWithPath: options.output)
        try writeVideo(episode: episode, options: options, world: world, output: output)
    }
} catch {
    fputs("Render failed: \(error)\n", stderr)
    exit(EXIT_FAILURE)
}
