//
//  TextMessage.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import Foundation
import SwiftUI

/// Holds a text message or other string to display to the user.
struct TextMessage: Identifiable, Equatable
{
    /// Needed to be able to participate in SwiftUI.
    let id = UUID()
    /// The text to display.
    var Message: String
    /// Foreground color.
    var FGColor: Color
    /// Background color of the text.
    var BGColor: Color
    /// Indicates whether the message should be bold or not.
    var Primary: Bool
    /// Source of the message.
    var MessageSource: MessageSources
}

/// All possible message sources.
enum MessageSources
{
    /// Internal message source, eg, system messages, errors, and the like.
    /// Also used to echo text sent to a remote instance.
    case Internal
    /// Messages from remote instances (various phones over the
    /// lifetime of the app).
    case Remote
}
