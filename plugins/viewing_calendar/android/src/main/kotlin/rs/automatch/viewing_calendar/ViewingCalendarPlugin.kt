package rs.automatch.viewing_calendar

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.CalendarContract
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

class ViewingCalendarPlugin : FlutterPlugin, ActivityAware, CalendarApi {
  private var activity: Activity? = null

  override fun addEvent(event: CalendarEvent): Boolean {
    val intent = Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI)
      .putExtra(CalendarContract.Events.TITLE, event.title)
      .putExtra(CalendarContract.Events.DESCRIPTION, event.description)
      .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, event.startMillis)
      .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, event.endMillis)
    val current = activity ?: return false
    return try {
      current.startActivity(intent)
      true
    } catch (_: ActivityNotFoundException) {
      false
    }
  }

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) =
    CalendarApi.setUp(binding.binaryMessenger, this)

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) =
    CalendarApi.setUp(binding.binaryMessenger, null)

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding.activity
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
    onAttachedToActivity(binding)

  override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

  override fun onDetachedFromActivity() {
    activity = null
  }
}
