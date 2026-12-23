//
//  MessageView.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import SwiftUI

struct MessageView: View
{
    var MessageText: String = "Test Message"
    var FGColor: Color = .black
    var IsInternal: Bool = false
    var IsPrimary: Bool = false
    
    var body: some View
    {
        VStack
        {
            HStack(alignment: .center)
            {
                if IsInternal
                {
                    Spacer()
                }
                Text(MessageText)
                    .bold(IsPrimary)
                    .foregroundStyle(FGColor)
                if !IsInternal
                {
                    Spacer()
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview
{
    MessageView(MessageText: "Now is the time.",
                FGColor: .red,
                IsInternal: true,
                IsPrimary: true)
}
