//
//  CountdownTimer.swift
//  DiceRollerMobile
//
//  Created by Kojo  on 8/23/25.
//


import Foundation

final class CountdownTimer {
    private var timer: DispatchSourceTimer?
    var onTick: ((Int) -> Void)?
    var onDone: (() -> Void)?

    func start(seconds: Int) {
        timer?.cancel()
        var remaining = seconds
        let t = DispatchSource.makeTimerSource()
        t.schedule(deadline: .now(), repeating: 1)
        t.setEventHandler { [weak self] in
            remaining -= 1
            if remaining <= 0 {
                self?.onTick?(0)
                self?.onDone?()
                self?.timer?.cancel()
                self?.timer = nil
            } else {
                self?.onTick?(remaining)
            }
        }
        timer = t
        onTick?(seconds)
        t.resume()
    }

    func cancel() { timer?.cancel(); timer = nil }
}
