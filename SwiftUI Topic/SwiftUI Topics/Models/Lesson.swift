//
//
//  Lesson.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `24/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///
import SwiftUI

// In your foundation alongside LessonProtocol
struct Lesson: LessonProtocol {
    let id          = UUID()
    let number:     Int
    let title:      String
    let subtitle:   String
    let icon:       String
    let section:    String?
    let visual:     AnyView
    let explanation: AnyView
    
    init(
            number:      Int,
            title:       String,
            subtitle:    String,
            icon:        String,
            section:     String? = nil,
            visual:      AnyView,
            explanation: AnyView,
        ) {
            self.number      = number
            self.title       = title
            self.subtitle    = subtitle
            self.icon        = icon
            self.section     = section
            self.visual      = visual
            self.explanation = explanation
        }
}
