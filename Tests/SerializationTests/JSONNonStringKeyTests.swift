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

import Testing
import Serialization
import SerializationJSON

@Suite("Non-string object keys")
struct JSONNonStringKeyTests {
    @Test(arguments: ["{{", "{ {", "{{}", "{[", "{1:2}", "{true:1}", "{null:1}", #"{"a":1,{"#, #"{"a":1, 2:3}"#])
    func rejectsNonStringKeys(json: String) {
        let bytes = Array(json.utf8)
        #expect(throws: DeserializationError.self) {
            try JSONDeserializer().deserialize([String: Int].self, from: bytes.span.bytes)
        }
    }

    @Test func reportsTheUnexpectedCharacter() {
        let bytes = Array("{{".utf8)
        let error = #expect(throws: DeserializationError.self) {
            try JSONDeserializer().deserialize([String: Int].self, from: bytes.span.bytes)
        }
        #expect(error?.userDebugDescription?.contains("at beginning of object key") == true)
    }

    @Test func preservesStringKeys() throws {
        let bytes = Array(#"{"a":1,"b":2}"#.utf8)
        #expect(try JSONDeserializer().deserialize([String: Int].self, from: bytes.span.bytes) == ["a": 1, "b": 2])
    }
}
