import SwiftSDL

public func check<T: SwiftSDLImage.WrappedOpaquePointer>(_ wrapper: T) throws -> T {
    if wrapper.pointer == nil {
        throw SDL_Error.error(SDL_GetError())
    }
    return wrapper
}
