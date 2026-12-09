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

// Apple 26 deployment support (fork-only). The standard library's
// `MutableRef` is `@available(anyAppleOS 27.0, *)` because its runtime
// metadata ships with the OS. This module-local copy of the Swift 6.4
// definition is emitted into this module, so the package can deploy to
// Apple 26. It shadows `Swift.MutableRef` in this module only; other
// platforms use the standard library type.
#if canImport(Darwin)
import Builtin

@safe
@usableFromInline
internal struct MutableRef<Value: ~Copyable>: ~Copyable, ~Escapable {
    @usableFromInline
    internal let pointer: UnsafeMutablePointer<Value>

    @_lifetime(&value)
    @_alwaysEmitIntoClient
    @_transparent
    internal init(_ value: inout Value) {
        unsafe pointer = UnsafeMutablePointer(Builtin.unprotectedAddressOf(&value))
    }
}

extension MutableRef where Value: ~Copyable {
    @_alwaysEmitIntoClient
    @_transparent
    internal var value: Value {
        @_unsafeSelfDependentResult
        @_transparent
        borrow {
            unsafe pointer.pointee
        }
        @_unsafeSelfDependentResult
        @_transparent
        mutate {
            unsafe &pointer.pointee
        }
    }
}
#endif
