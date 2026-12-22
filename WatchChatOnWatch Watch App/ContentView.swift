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
            TextFieldLink(prompt: Text("Message"))
            {
                Label(SendMe.isEmpty ? "Message" : SendMe,
                      systemImage: "square.and.pencil")
            } onSubmit:
            {
                SubmittedText in
                print("SubmittedText=\(SubmittedText)")
                SendMe = SubmittedText
                SendTextToElsewhere(SubmittedText)
            }
            /*
            TextField("Your message", text: $SendMe)
                .onSubmit
            {
                SendTextToElsewhere(SendMe)
            }
             */
            /*
            Button("Send")
            {
                SendTextToElsewhere(SendMe)
            }
            .frame(height: 24)
             */
            Divider()
            List(Connector.Received.reversed())
            {
                item in
                Text(item.Message)
            }
        }
        .padding()
    }
    
    func SendTextToElsewhere(_ Message: String)
    {
        guard !Message.isEmpty else
        {
            print("Nothing to send")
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
