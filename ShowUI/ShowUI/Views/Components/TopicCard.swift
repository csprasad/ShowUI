//
//  TopicCard.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct TopicCard: View {
    let topic: any TopicProtocol

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Image(systemName: topic.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(topic.accentColor)
                    .frame(width: 44, height: 44)
                    .background(topic.color, in: RoundedRectangle(cornerRadius: 13, style: .continuous))

                Spacer(minLength: 4)

                Text(topic.tag.uppercased())
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(0.6)
                    .foregroundStyle(topic.accentColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(topic.accentColor.opacity(0.09), in: Capsule())
                    .lineLimit(1)
            }
            .padding(.bottom, 15)

            Text(topic.title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(topic.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 5)

            Spacer(minLength: 14)

            HStack(spacing: 5) {
                Text("\(topic.lessons.count) lessons")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(topic.accentColor)
            }
            .padding(.top, 11)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color.primary.opacity(0.07))
                    .frame(height: 1)
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, minHeight: 184, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 19, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.045), lineWidth: 1)
        }
    }
}
