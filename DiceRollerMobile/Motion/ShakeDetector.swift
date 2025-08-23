import CoreMotion

final class ShakeDetector {
    private let motion = CMMotionManager()
    private let queue = OperationQueue()
    var onShake: (() -> Void)?

    func start() {
        guard motion.isAccelerometerAvailable else { return }
        motion.accelerometerUpdateInterval = 1.0/50.0
        motion.startAccelerometerUpdates(to: queue) { [weak self] data, _ in
            guard let a = data?.acceleration else { return }
            let mag = sqrt(a.x*a.x + a.y*a.y + a.z*a.z)
            if mag > 2.2 { // simple threshold
                self?.onShake?()
            }
        }
    }
    func stop() { motion.stopAccelerometerUpdates() }
}
