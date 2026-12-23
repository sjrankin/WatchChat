//
//  ContentView.swift
//  WatchChatOnWatch Watch App
//
//  Created by Stuart Rankin on 12/22/26.
//

import SwiftUI

struct ContentView: View
{
    let Connector: PhoneConnector
    @State var SendMe: String = ""
    
    var body: some View
    {
        VStack
        {
            List(Connector.Received.reversed())
            {
                item in
                HStack
                {
                    if !item.IsRemote
                    {
                        Spacer()
                    }
                    Text(item.Message)
                        .foregroundColor(item.FGColor)
                    if item.IsRemote
                    {
                        Spacer()
                    }
                }
            }
            .environment(\.defaultMinListRowHeight, 24)
            TextFieldLink(prompt: Text("Message"))
            {
                Label(SendMe.isEmpty ? "Message" : SendMe,
                      systemImage: "square.and.pencil")
            } onSubmit:
            {
                SubmittedText in
                SendMe = SubmittedText
                SendTextToElsewhere(SubmittedText)
            }
        }
        .padding()
    }
    
    func SendTextToElsewhere(_ Message: String)
    {
        guard !Message.isEmpty else
        {
            return
        }
        Connector.SendText(Message)
        SendMe = ""
    }
}

#Preview
{
    ContentView(Connector: PhoneConnector.Shared)
}
