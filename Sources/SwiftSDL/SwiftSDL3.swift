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

    init?()

    func handle(event: SDL_Event) -> SDL_AppResult
    func update(deltaTime: UInt64) -> SDL_AppResult
    func draw()
}

/// Conforms the attached class to `SwiftSDLApp` and generates the main callbacks
@attached(extension, conformances: SwiftSDLApp)
@attached(peer, names: named(SDL_AppInit), named(SDL_AppEvent), named(SDL_AppIterate), named(SDL_AppQuit))
public macro SDLApp() = #externalMacro(module: "SwiftSDLMacros", type: "SDLAppMacro")

public let SDL_WINDOW_FULLSCREEN: Uint64          = 0x0000000000000001    /**< window is in fullscreen mode */
public let SDL_WINDOW_OPENGL: Uint64              = 0x0000000000000002    /**< window usable with OpenGL context */
public let SDL_WINDOW_OCCLUDED: Uint64            = 0x0000000000000004    /**< window is occluded */
public let SDL_WINDOW_HIDDEN: Uint64              = 0x0000000000000008    /**< window is neither mapped onto the desktop nor shown in the taskbar/dock/window list; SDL_ShowWindow() is required for it to become visible */
public let SDL_WINDOW_BORDERLESS: Uint64          = 0x0000000000000010    /**< no window decoration */
public let SDL_WINDOW_RESIZABLE: Uint64           = 0x0000000000000020    /**< window can be resized */
public let SDL_WINDOW_MINIMIZED: Uint64           = 0x0000000000000040    /**< window is minimized */
public let SDL_WINDOW_MAXIMIZED: Uint64           = 0x0000000000000080    /**< window is maximized */
public let SDL_WINDOW_MOUSE_GRABBED: Uint64       = 0x0000000000000100    /**< window has grabbed mouse input */
public let SDL_WINDOW_INPUT_FOCUS: Uint64         = 0x0000000000000200    /**< window has input focus */
public let SDL_WINDOW_MOUSE_FOCUS: Uint64         = 0x0000000000000400    /**< window has mouse focus */
public let SDL_WINDOW_EXTERNAL: Uint64            = 0x0000000000000800    /**< window not created by SDL */
public let SDL_WINDOW_MODAL: Uint64               = 0x0000000000001000    /**< window is modal */
public let SDL_WINDOW_HIGH_PIXEL_DENSITY: Uint64  = 0x0000000000002000    /**< window uses high pixel density back buffer if possible */
public let SDL_WINDOW_MOUSE_CAPTURE: Uint64       = 0x0000000000004000    /**< window has mouse captured (unrelated to MOUSE_GRABBED) */
public let SDL_WINDOW_MOUSE_RELATIVE_MODE: Uint64 = 0x0000000000008000    /**< window has relative mode enabled */
public let SDL_WINDOW_ALWAYS_ON_TOP: Uint64       = 0x0000000000010000    /**< window should always be above others */
public let SDL_WINDOW_UTILITY: Uint64             = 0x0000000000020000    /**< window should be treated as a utility window, not showing in the task bar and window list */
public let SDL_WINDOW_TOOLTIP: Uint64             = 0x0000000000040000    /**< window should be treated as a tooltip and does not get mouse or keyboard focus, requires a parent window */
public let SDL_WINDOW_POPUP_MENU: Uint64          = 0x0000000000080000    /**< window should be treated as a popup menu, requires a parent window */
public let SDL_WINDOW_KEYBOARD_GRABBED: Uint64    = 0x0000000000100000    /**< window has grabbed keyboard input */
public let SDL_WINDOW_FILL_DOCUMENT: Uint64       = 0x0000000000200000    /**< window is in fill-document mode (Emscripten only), since SDL 3.4.0 */
public let SDL_WINDOW_VULKAN: Uint64              = 0x0000000010000000    /**< window usable for Vulkan surface */
public let SDL_WINDOW_METAL: Uint64               = 0x0000000020000000    /**< window usable for Metal view */
public let SDL_WINDOW_TRANSPARENT: Uint64         = 0x0000000040000000    /**< window with transparent buffer */
public let SDL_WINDOW_NOT_FOCUSABLE: Uint64       = 0x0000000080000000    /**< window should not be focusable */

public extension SDL_Event {
    var eventType: SDL_EventType {
        #if os(Windows)
        SDL_EventType(Int32(self.type))
        #else
        SDL_EventType(self.type)
        #endif
    }
}

public func SDL_GetAudioStreamInputChannelMap(_ stream: SDL_AudioStream, _ count: inout CInt) -> [CInt] {
    if let entries = _SDL_GetAudioStreamInputChannelMap(stream.pointer, &count) {
        let buffer = UnsafeBufferPointer(start: entries, count: Int(count))
        return buffer.map { $0 }
    } else {
        return []
    }
}

public func SDL_GetAudioStreamOutputChannelMap(_ stream: SDL_AudioStream, _ count: inout CInt) -> [CInt] {
    if let entries = _SDL_GetAudioStreamOutputChannelMap(stream.pointer, &count) {
        let buffer = UnsafeBufferPointer(start: entries, count: Int(count))
        return buffer.map { $0 }
    } else {
        return []
    }
}

public func SDL_GetEnvironmentVariables(_ env: SDL_Environment) -> [String] {
    var p = _SDL_GetEnvironmentVariables(env.pointer)
    var entries: [String] = []
    while let entry = p?.pointee {
        entries.append(String(cString: entry))
        p = p?.advanced(by: 1)
    }
    return entries
}

public func SDL_GetGamepadBindings(_ gamepad: SDL_Gamepad, _ count: inout CInt) -> [UnsafeMutablePointer<SDL_GamepadBinding>?] {
    if let entries = _SDL_GetGamepadBindings(gamepad.pointer, &count) {
        let buffer = UnsafeBufferPointer(start: entries, count: Int(count))
        return buffer.map { $0 }
    } else {
        return []
    }
}

public func SDL_GetGamepadMapping(_ gamepad: SDL_Gamepad) -> String? {
    guard let mapping = _SDL_GetGamepadMapping(gamepad.pointer) else {
        return nil
    }

    return String(cString: mapping)
}

public func SDL_GlobStorageDirectory(_ storage: SDL_Storage, _ path: UnsafePointer<CChar>!, _ pattern: UnsafePointer<CChar>!, _ flags: SDL_GlobFlags, _ count: inout CInt) -> [String] {
    var p = _SDL_GlobStorageDirectory(storage.pointer, path, pattern, flags, &count)
    var entries: [String] = []
    while let entry = p?.pointee {
        entries.append(String(cString: entry))
        p = p?.advanced(by: 1)
    }
    return entries
}

public func SDL_GetTrayEntries(_ menu: SDL_TrayMenu, _ count: inout CInt) -> [SDL_TrayEntry] {
    if let entries = _SDL_GetTrayEntries(menu.pointer, &count) {
        let buffer = UnsafeBufferPointer(start: entries, count: Int(count))
        return buffer.map { .init($0) }
    } else {
        return []
    }
}

public func SDL_IOprintf(_ context: SDL_IOStream, _ fmt: UnsafePointer<CChar>!) -> size_t {
    fatalError("'_SDL_IOprintf' is unavailable: Variadic function is unavailable")
}

public func SDL_RenderDebugTextFormat(_ renderer: SDL_Renderer, _ x: CFloat, _ y: CFloat, _ fmt: UnsafePointer<CChar>!) -> CBool {
    fatalError("'_SDL_RenderDebugTextFormat' is unavailable: Variadic function is unavailable")
}
