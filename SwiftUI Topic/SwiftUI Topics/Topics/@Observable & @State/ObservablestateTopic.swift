//
//
//  ObservablestateTopic.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `12/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI
import Observation

// MARK: - @Observable & @State Deep Dive Topic
struct ObservableStateTopic: TopicProtocol {
    let id          = UUID()
    let title       = "@Observable & @State"
    let subtitle    = "State ownership, observation, bindings, environment and the new Observation framework"
    let icon        = "circle.dashed.inset.filled"
    let color       = Color(hex: "#F0FDF4")
    let accentColor = Color(hex: "#15803D")
    let tag         = "Foundations"

    @MainActor
    var lessons: [AnyLesson] {
        ObservableStateLessons.all.map { AnyLesson($0) }
    }
}

enum ObservableStateLessons {
    @MainActor
    static let all: [any LessonProtocol] = [
        Lesson(number: 1, title: "@State fundamentals",      subtitle: "What @State owns, value vs reference, lifecycle, when views re-render",    icon: "circle.dashed.inset.filled",          visual: AnyView(StateFoundationsVisual()),    explanation: AnyView(StateFoundationsExplanation())),
        Lesson(number: 2, title: "@Binding deep dive",       subtitle: "Two-way binding, Binding(get:set:), parent-child communication",            icon: "arrow.left.arrow.right.circle.fill",  visual: AnyView(BindingDeepDiveVisual()),     explanation: AnyView(BindingDeepDiveExplanation())),
        Lesson(number: 3, title: "@Observable basics",       subtitle: "The new Observation framework - @Observable vs ObservableObject",          icon: "eye.circle.fill",                     visual: AnyView(ObservableBasicsVisual()),    explanation: AnyView(ObservableBasicsExplanation())),
        Lesson(number: 4, title: "Fine-grained observation", subtitle: "Per-property tracking, access patterns, avoiding unnecessary renders",      icon: "line.diagonal.arrow",                 visual: AnyView(FineGrainedVisual()),         explanation: AnyView(FineGrainedExplanation())),
        Lesson(number: 5, title: "@State with @Observable",  subtitle: "@State var model = MyModel() - ownership and lifetime in SwiftUI",          icon: "square.and.pencil.circle.fill",       visual: AnyView(StateWithObservableVisual()), explanation: AnyView(StateWithObservableExplanation())),
        Lesson(number: 6, title: "@Environment with models", subtitle: ".environment(model) - injecting @Observable into the view tree",            icon: "arrow.down.left.and.arrow.up.right.circle.fill", visual: AnyView(EnvironmentModelsVisual()), explanation: AnyView(EnvironmentModelsExplanation())),
        Lesson(number: 7, title: "Old vs new patterns",      subtitle: "ObservableObject + @StateObject/@ObservedObject vs the new Observation",   icon: "arrow.triangle.2.circlepath",         visual: AnyView(OldVsNewVisual()),            explanation: AnyView(OldVsNewExplanation())),
        Lesson(number: 8, title: "Patterns & pitfalls",      subtitle: "Render budgets, identity, derived state, common mistakes and solutions",    icon: "exclamationmark.triangle.fill",       visual: AnyView(ObsPatternsVisual()),         explanation: AnyView(ObsPatternsExplanation())),
    ]
}
