//
//  UncheckedReplyHandler.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import Foundation

/// Needed to be able to call a reply handler in a WCSession when the delegate is
/// nonisolated and in a Task.
nonisolated struct UncheckedReplyHandler: @unchecked Sendable
{
    let reply: ([String: Any]) -> Void
}
