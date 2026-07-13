//
//  SpinComponent.swift
//  Outrage_Odyssey_Project
//
//  Created by Jeremias Rodriguez on 7/12/26.
//

import RealityKit

/// A component that spins the entity around a given axis.
struct SpinComponent: Component {
    let spinAxis: SIMD3<Float> = [0, 1, 0]
}
