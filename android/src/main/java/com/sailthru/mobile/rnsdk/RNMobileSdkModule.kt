package com.sailthru.mobile.rnsdk

import android.location.Location
import androidx.annotation.VisibleForTesting
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_DEVICE
import com.sailthru.mobile.sdk.MobileSdk
import java.lang.reflect.InvocationTargetException

class RNMobileSdkModule(private val reactContext: ReactApplicationContext) : NativeRNMobileSdkSpec(reactContext) {

    companion object {
        const val NAME = "RNMobileSdk"
        fun setWrapperInfo() {
            try {
                val cArg = arrayOf(String::class.java, String::class.java)
                val companionClass = MobileSdk.Companion::class.java
                val setWrapperMethod = companionClass.getDeclaredMethod("setWrapper", *cArg)

                setWrapperMethod.isAccessible = true
                setWrapperMethod.invoke(MobileSdk.Companion, "React Native", "21.0.0")
            } catch (e: NoSuchMethodException) {
                e.printStackTrace()
            } catch (e: IllegalAccessException) {
                e.printStackTrace()
            } catch (e: InvocationTargetException) {
                e.printStackTrace()
            }
        }
    }

    @VisibleForTesting
    var sdk = MobileSdk()

    init {
        setWrapperInfo()
    }

    override fun getName(): String {
        return NAME
    }

    override fun updateLocation(lat: Double, lon: Double) {
        val location = Location("React-Native").apply {
            latitude = lat
            longitude = lon
        }
        sdk.updateLocation(location)
    }

    override fun getDeviceID(promise: Promise?) {
        promise ?: return
        sdk.getDeviceId(object : MobileSdk.Handler<String?> {
            override fun onSuccess(value: String?) {
                promise.resolve(value)
            }

            override fun onFailure(error: Exception) {
                promise.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun setGeoIPTrackingEnabled(enabled: Boolean, promise: Promise?) {
        sdk.setGeoIpTrackingEnabled(enabled, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun setCrashHandlersEnabled(enabled: Boolean) {
        // noop. It's here to share signatures with iOS.
    }

    override fun registerForPushNotifications() {
        val activity = reactContext.currentActivity ?: return
        sdk.requestNotificationPermission(activity)
    }

    override fun syncNotificationSettings() {
        sdk.syncNotificationSettings()
    }

    override fun setInAppNotificationsEnabled(enabled: Boolean) {
        sdk.setInAppNotificationsEnabled(enabled)
    }
}
