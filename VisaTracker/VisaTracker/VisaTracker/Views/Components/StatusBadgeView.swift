//
//  StatusBadgeView.swift
//  VisaTracker
//
//  Created by melih can durmaz on 24.01.2026.
//

import SwiftUI

struct StatusBadgeView: View {
    let status: VisaStatus
    
    var body: some View {
        Text(status.label)
            .font(.caption)
            .fontWeight(.bold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.color.opacity(0.15))
            .foregroundColor(status.color)
            .cornerRadius(8)
    }
}
