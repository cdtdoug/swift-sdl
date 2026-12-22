//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===----------------------------------------------------------------------===//

public protocol SwiftSDLApp {
    static var initFlags: SDL_InitFlags { get }
    var lastTime: UInt64 { get set }

    init() throws

    func handle(event: SDL_Event) throws -> SDL_AppResult
    func update(deltaTime: UInt64) throws -> SDL_AppResult
    func draw() throws
    func showError(message: String)
}

extension SwiftSDLApp {
    public func showError(message: String) {
        print(message)
    }
}

public enum SDL_Error: Error {
    case error(String)
}

public func check<T: SwiftSDL.WrappedOpaquePointer>(_ wrapper: T) throws -> T {
    if wrapper.pointer == nil {
        throw SDL_Error.error(SDL_GetError())
    }
    return wrapper
}

public func check<T>(_ pointer: UnsafeMutablePointer<T>?) throws -> UnsafeMutablePointer<T> {
    guard let pointer else {
        throw SDL_Error.error(SDL_GetError())
    }
    return pointer
}

public func check<T>(_ pointer: UnsafePointer<T>?) throws -> UnsafePointer<T> {
    guard let pointer else {
        throw SDL_Error.error(SDL_GetError())
    }
    return pointer
}

public func check(_ result: CBool) throws {
    if !result {
        throw SDL_Error.error(SDL_GetError())
    }
}

/// Conforms the attached class to `SwiftSDLApp` and generates the main callbacks
@attached(extension, conformances: SwiftSDLApp)
@attached(peer, names: named(SDL_AppInit), named(SDL_AppEvent), named(SDL_AppIterate), named(SDL_AppQuit))
public macro SDLApp() = #externalMacro(module: "SwiftSDLMacros", type: "SDLAppMacro")
