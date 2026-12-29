import ActivityKit
import SwiftUI
import WidgetKit

// The live_activities plugin looks for this exact name. Do not rename it.
struct LiveActivitiesAppAttributes: ActivityAttributes, Identifiable {
  public typealias LiveDeliveryData = ContentState

  public struct ContentState: Codable, Hashable {}

  var id = UUID()
}

/// Must match `OrderLiveActivityService.appGroupId` and the entitlements files.
private let sharedDefaults = UserDefaults(suiteName: "group.com.zesty.food")

/// The order values sent by `OrderLiveActivityService` in Dart.
private struct OrderInfo {
  let restaurant: String
  let status: String
  let message: String
  /// Index of the Dart `OrderStatus`: 0 confirmed ... 3 delivered, 4 cancelled.
  let step: Int

  init(_ attributes: LiveActivitiesAppAttributes) {
    func key(_ name: String) -> String { "\(attributes.id)_\(name)" }
    restaurant = sharedDefaults?.string(forKey: key("restaurant")) ?? ""
    status = sharedDefaults?.string(forKey: key("status")) ?? ""
    message = sharedDefaults?.string(forKey: key("message")) ?? ""
    step = sharedDefaults?.integer(forKey: key("step")) ?? 0
  }

  var isCancelled: Bool { step == 4 }

  var icon: String {
    switch step {
    case 0: return "checkmark.circle.fill"
    case 1: return "fork.knife"
    case 2: return "bicycle"
    case 3: return "house.fill"
    default: return "xmark.circle.fill"
    }
  }

  var color: Color {
    switch step {
    case 3: return Color(red: 0.13, green: 0.77, blue: 0.37)
    case 4: return Color(red: 0.94, green: 0.27, blue: 0.27)
    default: return Color(red: 1.0, green: 0.42, blue: 0.21)
    }
  }

  /// The Dynamic Island only fits a few characters beside the camera.
  var shortStatus: String {
    switch step {
    case 0: return "Placed"
    case 1: return "Cooking"
    case 2: return "On way"
    case 3: return "Arrived"
    default: return "Closed"
    }
  }
}

/// Three bars that fill up as the order moves along.
private struct OrderProgress: View {
  let order: OrderInfo

  var body: some View {
    if !order.isCancelled {
      HStack(spacing: 4) {
        ForEach(1..<4, id: \.self) { index in
          Capsule()
            .fill(index <= order.step ? order.color : Color.gray.opacity(0.35))
            .frame(height: 5)
        }
      }
    }
  }
}

private struct LockScreenCard: View {
  let order: OrderInfo

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 12) {
        Image(systemName: order.icon)
          .font(.title2)
          .foregroundColor(order.color)
          .frame(width: 32)
        VStack(alignment: .leading, spacing: 2) {
          Text(order.status).font(.headline)
          Text(order.message)
            .font(.subheadline)
            .foregroundColor(.white.opacity(0.75))
        }
        Spacer(minLength: 0)
      }
      OrderProgress(order: order)
      Text(order.restaurant)
        .font(.caption)
        .foregroundColor(.white.opacity(0.75))
    }
    .foregroundColor(.white)
    .padding()
  }
}

@main
struct OrderWidgetBundle: WidgetBundle {
  var body: some Widget {
    OrderLiveActivity()
  }
}

struct OrderLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: LiveActivitiesAppAttributes.self) { context in
      LockScreenCard(order: OrderInfo(context.attributes))
        .activityBackgroundTint(Color(red: 0.10, green: 0.10, blue: 0.18))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      let order = OrderInfo(context.attributes)

      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: order.icon)
            .font(.title2)
            .foregroundColor(order.color)
            .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.center) {
          Text(order.status).font(.headline)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(spacing: 10) {
            Text(order.message)
              .font(.subheadline)
              .foregroundColor(.secondary)
            OrderProgress(order: order)
          }
          .padding(.horizontal, 4)
        }
      } compactLeading: {
        Image(systemName: order.icon).foregroundColor(order.color)
      } compactTrailing: {
        Text(order.shortStatus)
          .font(.caption2)
          .foregroundColor(order.color)
      } minimal: {
        Image(systemName: order.icon).foregroundColor(order.color)
      }
      .keylineTint(order.color)
    }
  }
}
