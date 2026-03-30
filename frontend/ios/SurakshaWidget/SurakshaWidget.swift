import SwiftUI
import WidgetKit

struct SurakshaWidgetEntryView: View {
  var entry: Provider.Entry
  @Environment(\.colorScheme) private var colorScheme

  var body: some View {
    let content = VStack(spacing: 14) {
      Spacer(minLength: 0)

      Link(destination: URL(string: "suraksha://sos")!) {
        ZStack {
          Circle()
            .fill(Color(red: 1.0, green: 0.23, blue: 0.19))
            .frame(width: 92, height: 92)
            .shadow(color: Color(red: 1.0, green: 0.23, blue: 0.19).opacity(0.28), radius: 18, y: 10)

          Text("SOS")
            .font(.system(size: 28, weight: .black, design: .rounded))
            .foregroundColor(.white)
        }
      }
      .accessibilityLabel("Trigger SOS")

      VStack(spacing: 4) {
        Text(entry.status)
          .font(.system(size: 17, weight: .bold, design: .rounded))
          .foregroundColor(statusColor)
          .multilineTextAlignment(.center)

        Text(entry.detail)
          .font(.system(size: 12, weight: .medium, design: .rounded))
          .foregroundColor(secondaryTextColor)
          .multilineTextAlignment(.center)
          .lineLimit(2)
      }

      Spacer(minLength: 0)
    }
    .padding(18)
    .frame(maxWidth: .infinity, maxHeight: .infinity)

    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(for: .widget) {
        backgroundView
      }
    } else {
      content
        .background(backgroundView)
    }
  }

  private var backgroundView: some View {
    RoundedRectangle(cornerRadius: 28, style: .continuous)
      .fill(colorScheme == .dark ? Color(red: 0.08, green: 0.11, blue: 0.17) : .white)
      .overlay(
        RoundedRectangle(cornerRadius: 28, style: .continuous)
          .stroke(
            colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06),
            lineWidth: 1
          )
      )
  }

  private var statusColor: Color {
    switch entry.status {
    case "Alert Sent":
      return Color(red: 1.0, green: 0.23, blue: 0.19)
    case "Offline Mode":
      return Color(red: 1.0, green: 0.62, blue: 0.04)
    default:
      return Color(red: 0.08, green: 0.72, blue: 0.48)
    }
  }

  private var secondaryTextColor: Color {
    colorScheme == .dark ? Color.white.opacity(0.74) : Color.black.opacity(0.62)
  }
}

struct SurakshaWidget: Widget {
  let kind: String = "SurakshaWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider()) { entry in
      SurakshaWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Suraksha SOS")
    .description("Trigger emergency response and read the latest SOS status instantly.")
    .supportedFamilies([.systemSmall])
  }
}
