//
//  widgetBundle.swift
//  widget
//

import WidgetKit
import SwiftUI

@main
struct CangjieWidgetBundle: WidgetBundle {
    var body: some Widget {
        DailyHanziWidget()
        DidYouKnowWidget()
        PoemWidget()
    }
}
