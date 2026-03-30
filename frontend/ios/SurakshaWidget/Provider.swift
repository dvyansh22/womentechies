import Foundation
import WidgetKit

enum SurakshaWidgetConfig {
  static let appGroupId = "group.com.suraksha.app"
  static let statusKey = "sos_status"
  static let detailKey = "sos_detail"
}

struct SurakshaWidgetEntry: TimelineEntry {
  let date: Date
  let status: String
  let detail: String
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> SurakshaWidgetEntry {
    SurakshaWidgetEntry(
      date: Date(),
      status: "Safe",
      detail: "Ready for instant help"
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (SurakshaWidgetEntry) -> Void) {
    completion(loadEntry())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<SurakshaWidgetEntry>) -> Void) {
    let entry = loadEntry()
    let refreshDate = Calendar.current.date(byAdding: .minute, value: 1, to: Date()) ?? Date()
    completion(Timeline(entries: [entry], policy: .after(refreshDate)))
  }

  private func loadEntry() -> SurakshaWidgetEntry {
    let defaults = UserDefaults(suiteName: SurakshaWidgetConfig.appGroupId)
    let status = defaults?.string(forKey: SurakshaWidgetConfig.statusKey) ?? "Safe"
    let detail = defaults?.string(forKey: SurakshaWidgetConfig.detailKey) ?? "Ready for instant help"

    return SurakshaWidgetEntry(
      date: Date(),
      status: status,
      detail: detail
    )
  }
}
