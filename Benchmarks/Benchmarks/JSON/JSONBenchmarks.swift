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
import NewCodable

// Each benchmark has a variant per implementation:
//   old    - Foundation's JSONEncoder/JSONDecoder with Codable (the baseline)
//   new    - NewJSONEncoder/NewJSONDecoder via JSONEncodable/JSONDecodable
//   common - NewJSONEncoder/NewJSONDecoder via CommonEncodable/CommonDecodable
//
// To compare against the old numbers, use `swift package benchmark baseline compare`.

private func registerDecode<T: Codable & JSONDecodable & CommonDecodable>(
    _ name: String, _ type: T.Type, data: Data
) {
    Benchmark("\(name)-decode-old", configuration: .standard) { benchmark in
        let decoder = JSONDecoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! decoder.decode(T.self, from: data))
        }
    }
    Benchmark("\(name)-decode-new", configuration: .standard) { benchmark in
        let decoder = NewJSONDecoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! (decoder as any JSONTopLevelDecoder).decode(T.self, from: data))
        }
    }
    Benchmark("\(name)-decode-common-new", configuration: .standard) { benchmark in
        let decoder = NewJSONDecoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! (decoder as any CommonTopLevelDecoder).decode(T.self, from: data))
        }
    }
}

private func registerEncode<T: Codable & JSONDecodable & JSONEncodable & CommonEncodable>(
    _ name: String, _ type: T.Type, data: Data
) {
    let value = try! JSONDecoder().decode(T.self, from: data)

    Benchmark("\(name)-encode-old", configuration: .standard) { benchmark in
        let encoder = JSONEncoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! encoder.encode(value))
        }
    }
    Benchmark("\(name)-encode-new", configuration: .standard) { benchmark in
        let encoder = NewJSONEncoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! (encoder as any JSONTopLevelEncoder).encode(value))
        }
    }
    Benchmark("\(name)-encode-common-new", configuration: .standard) { benchmark in
        let encoder = NewJSONEncoder()
        for _ in benchmark.scaledIterations {
            blackHole(try! (encoder as any CommonTopLevelEncoder).encode(value))
        }
    }
}

let benchmarks = {
    registerDecode("twitter", Twitter.self, data: twitterData)
    registerEncode("twitter", Twitter.self, data: twitterData)
    registerDecode("canada", CoordinateFormat.self, data: canadaData)
    registerEncode("canada", CoordinateFormat.self, data: canadaData)
    registerDecode("catalog", Catalog.self, data: catalogData)
    registerEncode("catalog", Catalog.self, data: catalogData)

    registerMatrixBenchmarks()
}
