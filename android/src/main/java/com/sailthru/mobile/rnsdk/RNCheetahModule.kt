package com.sailthru.mobile.rnsdk

import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_DEVICE
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_KEY
import com.sailthru.mobile.sdk.Cheetah
import com.sailthru.mobile.sdk.MobileSdk

class RNCheetahModule(reactContext: ReactApplicationContext) : NativeRNCheetahSpec(reactContext) {

    companion object {
        const val NAME = "RNCheetah"
    }

    override fun getName(): String {
        return NAME
    }

    override fun logRegistrationEvent(userId: String?, promise: Promise?) {
        createCheetah(promise)?.logRegistrationEvent(userId, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(null)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    //Helper method for instantiating Cheetah
    fun createCheetah(promise: Promise? = null): Cheetah? = try {
        Cheetah()
    } catch (e: Exception) {
        promise?.reject(ERROR_CODE_KEY,  e.message)
        null
    }
}
