import UIKit
import CoreML
import Vision

struct Capture {
    let image: UIImage
    let grid: DepthGrid
    var proposals: [Proposal]
    var modelError = false
    var aspect: Double { image.size.width / image.size.height }
}

enum Detection {
    static func fingers(_ image: CGImage) -> [FingerAxis] {
        fingers(VNImageRequestHandler(cgImage: image, orientation: .up))
    }

    static func fingers(_ handler: VNImageRequestHandler) -> [FingerAxis] {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1
        try? handler.perform([request])
        guard let hand = request.results?.first else { return [] }
        typealias Joint = VNHumanHandPoseObservation.JointName
        let pairs: [(Joint,Joint)] = [(.thumbTip,.thumbIP), (.indexTip,.indexDIP),
                                       (.middleTip,.middleDIP), (.ringTip,.ringDIP), (.littleTip,.littleDIP)]
        return pairs.enumerated().compactMap { index, pair in
            guard let a = try? hand.recognizedPoint(pair.0), let b = try? hand.recognizedPoint(pair.1),
                  a.confidence > 0.25, b.confidence > 0.25 else { return nil }
            return FingerAxis(finger: index, tip: Point(a.x, 1-a.y), joint: Point(b.x, 1-b.y))
        }
    }

    static func mask(_ image: CGImage) throws -> [Proposal] {
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndGPU
        guard let url = Bundle.main.url(forResource: "NailMask", withExtension: "mlmodelc") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let model = try MLModel(contentsOf: url, configuration: config)
        guard let constraint = model.modelDescription.inputDescriptionsByName["photo"]?.imageConstraint else {
            throw CocoaError(.coderInvalidValue)
        }
        let feature = try MLFeatureValue(cgImage: image, constraint: constraint,
            options: [.cropAndScale: VNImageCropAndScaleOption.scaleFill.rawValue])
        let provider = try MLDictionaryFeatureProvider(dictionary: ["photo":feature])
        let prediction = try model.prediction(from: provider)
        guard let arr = prediction.featureValue(for: "probability")?.multiArrayValue,
              let side = arr.shape.last?.intValue, side*side == arr.count else {
            throw CocoaError(.coderInvalidValue)
        }
        let values = (0..<arr.count).map { arr[$0].floatValue }
        var result = Regions.find(mask: values, side: side, aspect: Double(image.width)/Double(image.height),
                                  axes: fingers(image))
        if let edges = Edges(image) {
            for i in result.indices { result[i].marks = edges.adjust(result[i].marks) }
        }
        return result
    }
}
