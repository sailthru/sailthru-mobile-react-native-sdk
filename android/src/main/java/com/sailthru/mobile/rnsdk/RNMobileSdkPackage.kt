package com.sailthru.mobile.rnsdk

import com.facebook.react.BaseReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.module.model.ReactModuleInfo
import com.facebook.react.module.model.ReactModuleInfoProvider

class RNMobileSdkPackage: BaseReactPackage() {
    override fun getModule(
        name: String,
        reactContext: ReactApplicationContext
    ): NativeModule? {
        return when (name) {
            RNMobileSdkModule.NAME -> RNMobileSdkModule(reactContext)
            RNSailthruModule.NAME -> RNSailthruModule(reactContext)
            RNCheetahModule.NAME -> RNCheetahModule(reactContext)
            RNMessageStreamModule.NAME -> RNMessageStreamModule(reactContext)
            else -> null
        }
    }

    override fun getReactModuleInfoProvider(): ReactModuleInfoProvider {
        return ReactModuleInfoProvider {
            hashMapOf<String, ReactModuleInfo>(
                RNMobileSdkModule.NAME to ReactModuleInfo(
                    RNMobileSdkModule.NAME,
                    RNMobileSdkModule::class.toString(),
                    false,
                    false,
                    false,
                    true
                ),
                RNSailthruModule.NAME to ReactModuleInfo(
                    RNSailthruModule.NAME,
                    RNSailthruModule::class.toString(),
                    false,
                    false,
                    false,
                    true
                ),
                RNCheetahModule.NAME to ReactModuleInfo(
                    RNCheetahModule.NAME,
                    RNCheetahModule::class.toString(),
                    false,
                    false,
                    false,
                    true
                ),
                RNMessageStreamModule.NAME to ReactModuleInfo(
                    RNMessageStreamModule.NAME,
                    RNMessageStreamModule::class.toString(),
                    false,
                    false,
                    false,
                    true
                )
            )
        }
    }
}
