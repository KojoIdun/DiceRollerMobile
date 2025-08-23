//
//  DiceSceneView.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/23/25.
//


import SwiftUI
import SceneKit

struct DiceSceneView: UIViewRepresentable {
    let isRolling: Bool
    let value: Int?

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = SCNScene()
        view.allowsCameraControl = false
        view.backgroundColor = .clear

        let box = SCNBox(width: 1, height: 1, length: 1, chamferRadius: 0.1)
        let node = SCNNode(geometry: box)
        view.scene?.rootNode.addChildNode(node)
        view.scene?.rootNode.addChildNode({
            let cam = SCNCamera(); cam.zFar = 100
            let n = SCNNode()
            n.camera = cam; n.position = SCNVector3(0,0,3)
            return n
        }())
        context.coordinator.node = node
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if isRolling {
            if uiView.isPlaying == false {
                uiView.play(nil)
            }
            context.coordinator.node?.runAction(.repeatForever(.rotateBy(x: 1, y: 1, z: 0.5, duration: 0.6)), forKey: "spin")
        } else {
            uiView.stop(nil)
            context.coordinator.node?.removeAction(forKey: "spin")
            // Optionally orient to "value" here
        }
    }

    func makeCoordinator() -> Coord { Coord() }
    final class Coord { weak var node: SCNNode? }
}
