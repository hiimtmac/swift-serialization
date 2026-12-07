//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===----------------------------------------------------------------------===//

import Benchmark
import Foundation
import Serialization
import SerializationJSON

// Each benchmark has a variant per implementation:
//   old    - Foundation's JSONEncoder/JSONDecoder with Codable (the baseline)
//   new    - JSONSerializer/JSONDeserializer via JSONSerializable/JSONDeserializable
//   common - JSONSerializer/JSONDeserializer via CommonSerializable/CommonDeserializable
//
// To compare against the old numbers, use `swift package benchmark baseline compare`.

private func registerDeserialize<T: Codable & JSONDeserializable & CommonDeserializable>(
    _ name: String, _ type: T.Type, data: Data
) {
    Benchmark("\(name)-deserialize-old", configuration: .standard) { benchmark in
        let deserializer = JSONDecoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! deserializer.decode(T.self, from: data))
        }
    }
    Benchmark("\(name)-deserialize-new", configuration: .standard) { benchmark in
        let deserializer = JSONDeserializer()
        for _ in benchmark.scaledIterations {
            blackHole(try! (deserializer as any JSONTopLevelDeserializer).deserialize(T.self, from: data))
        }
    }
    Benchmark("\(name)-deserialize-common-new", configuration: .standard) { benchmark in
        let deserializer = JSONDeserializer()
        for _ in benchmark.scaledIterations {
            blackHole(try! (deserializer as any CommonTopLevelDeserializer).deserialize(T.self, from: data))
        }
    }
}

private func registerSerialize<T: Codable & JSONDeserializable & JSONSerializable & CommonSerializable>(
    _ name: String, _ type: T.Type, data: Data
) {
    let value = try! JSONDecoder().decode(T.self, from: data)

    Benchmark("\(name)-serialize-old", configuration: .standard) { benchmark in
        let serializer = JSONEncoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! serializer.encode(value))
        }
    }
    Benchmark("\(name)-serialize-new", configuration: .standard) { benchmark in
        let serializer = JSONSerializer()
        for _ in benchmark.scaledIterations {
            blackHole(try! (serializer as any JSONTopLevelSerializer).serialize(value))
        }
    }
    Benchmark("\(name)-serialize-common-new", configuration: .standard) { benchmark in
        let serializer = JSONSerializer()
        for _ in benchmark.scaledIterations {
            blackHole(try! (serializer as any CommonTopLevelSerializer).serialize(value))
        }
    }
}

let benchmarks = {
    registerDeserialize("twitter", Twitter.self, data: twitterData)
    registerSerialize("twitter", Twitter.self, data: twitterData)
    registerDeserialize("canada", CoordinateFormat.self, data: canadaData)
    registerSerialize("canada", CoordinateFormat.self, data: canadaData)
    registerDeserialize("catalog", Catalog.self, data: catalogData)
    registerSerialize("catalog", Catalog.self, data: catalogData)

    registerMatrixBenchmarks()
}
