//
//  LessonRowCard.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct LessonRowCard: View {
    let lesson: AnyLesson
    let accentColor: Color
    var isCompleted: Bool = false

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: lesson.icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(accentColor)
                .frame(width: 42, height: 42)
                .background(accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    Text(String(format: "%02d", lesson.number))
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.tertiary)
                    if isCompleted {
                        Text("COMPLETED")
                            .font(.system(size: 8, weight: .bold, design: .rounded))
                            .tracking(0.5)
                            .foregroundStyle(accentColor)
                    }
                }

                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(lesson.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 4)

            Image(systemName: isCompleted ? "checkmark.circle.fill" : "chevron.right")
                .font(isCompleted ? .subheadline.weight(.semibold) : .caption.weight(.semibold))
                .foregroundStyle(isCompleted ? accentColor : Color.secondary.opacity(0.55))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.045), lineWidth: 1)
        }
    }
}
