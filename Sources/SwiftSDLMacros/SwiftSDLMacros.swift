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
import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// Attached to a class to make it a SwiftSDL app.
///
///     @SDLApp
///     final class MyApp { ... }
///
public struct SDLAppMacro {}

extension SDLAppMacro: ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard declaration.is(ClassDeclSyntax.self) else {
            throw MacroExpansionErrorMessage("@SDLApp can only be applied to a class")
        }

        // `protocols` only contains the conformances the class doesn't already have.
        guard !protocols.isEmpty else {
            return []
        }

        let inheritance = InheritanceClauseSyntax {
            for proto in protocols {
                InheritedTypeSyntax(type: proto)
            }
        }
        return [
            ExtensionDeclSyntax(
                extendedType: type,
                inheritanceClause: inheritance
            ) {}
        ]
    }
}

extension SDLAppMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let classDecl = declaration.as(ClassDeclSyntax.self) else {
            throw MacroExpansionErrorMessage("@SDLApp can only be applied to a class")
        }

        let className = classDecl.name.trimmed

        return [
            """
            @_cdecl("SDL_AppInit") public func SDL_AppInit(
                _ appState: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                _ argc: Int32,
                _ argv: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?
            ) -> SDL_AppResult {
                guard let appState else {
                    return SDL_APP_FAILURE
                }

                guard SDL_Init(SDL_INIT_VIDEO) else {
                    return SDL_APP_FAILURE
                }

                do {
                    let state = try \(className)()
                    appState.pointee = Unmanaged.passRetained(state).toOpaque()
                    state.lastTime = SDL_GetTicks()
                    return SDL_APP_CONTINUE
                } catch let SDL_Error.error(message) {
                    print("SDL Error:", message)
                    return SDL_APP_FAILURE
                } catch {
                    print("Error:", error)
                    return SDL_APP_FAILURE
                }
            }
            """,

            """
            @_cdecl("SDL_AppEvent") public func SDL_AppEvent(
                _ appState: UnsafeMutableRawPointer!,
                _ event: UnsafeMutablePointer<SDL_Event>!
            ) -> SDL_AppResult {
                let appState: \(className) = Unmanaged.fromOpaque(appState).takeUnretainedValue()

                do {
                    return try appState.handle(event: event.pointee)
                } catch let SDL_Error.error(message) {
                    appState.showError(message: "SDL Error: \\(message)")
                    return SDL_APP_FAILURE
                } catch {
                    appState.showError(message: "Error: \\(error)")
                    return SDL_APP_FAILURE
                }
            }
            """,

            """
            @_cdecl("SDL_AppIterate") public func SDL_AppIterate(
                _ appState: UnsafeMutableRawPointer!,
            ) -> SDL_AppResult {
                let appState: \(className) = Unmanaged.fromOpaque(appState).takeUnretainedValue()

                do {
                    let currTime = SDL_GetTicks()

                    let result = try appState.update(deltaTime: currTime - appState.lastTime)
                    guard result == SDL_APP_CONTINUE else {
                        return result
                    }

                    try appState.draw()
                    appState.lastTime = currTime
                    return result
                } catch let SDL_Error.error(message) {
                    appState.showError(message: "SDL Error: \\(message)")
                    return SDL_APP_FAILURE
                } catch {
                    appState.showError(message: "Error: \\(error)")
                    return SDL_APP_FAILURE
                }
            }
            """,

            """
            @_cdecl("SDL_AppQuit") public func SDL_AppQuit(
                _ appState: UnsafeMutableRawPointer!,
            ) {
                if let appState {
                    _ = Unmanaged<\(className)>.fromOpaque(appState).takeRetainedValue()
                }
            }
            """
        ]
    }
}

@main
struct SwiftSDLMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        SDLAppMacro.self,
    ]
}
