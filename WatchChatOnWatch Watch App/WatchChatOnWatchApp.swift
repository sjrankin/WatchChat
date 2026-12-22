//
//  WatchChatOnWatchApp.swift
//  WatchChatOnWatch Watch App
//
//  Created by Stuart Rankin on 12/22/26.
//

import SwiftUI

@main
struct WatchChatOnWatch_Watch_AppApp: App
{
    let Connector = PhoneConnector.Shared
    
    var body: some Scene
    {
        WindowGroup
        {
            ContentView(Connector: Connector)
        }
    }
}
