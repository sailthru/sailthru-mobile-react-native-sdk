package com.sailthru.mobile.rnsdk

import androidx.annotation.VisibleForTesting
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.ReadableMap
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_DEVICE
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_KEY
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_PURCHASE
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_TRACKING
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_VARS
import com.sailthru.mobile.sdk.Sailthru
import com.sailthru.mobile.sdk.MobileSdk
import com.sailthru.mobile.sdk.enums.MergeRules
import com.sailthru.mobile.sdk.model.AttributeMap
import com.sailthru.mobile.sdk.model.Purchase
import org.json.JSONException
import org.json.JSONObject
import java.net.URI
import java.net.URISyntaxException
import java.util.ArrayList
import java.util.Date

class RNSailthruModule(reactContext: ReactApplicationContext) : NativeRNSailthruSpec(reactContext) {

    companion object {
        const val NAME = "RNSailthru"
    }

    @VisibleForTesting
    internal var jsonConverter = JsonConverter()

    override fun getName(): String {
        return NAME
    }

    override fun setAttributes(readableMap: ReadableMap?, promise: Promise?) {
        readableMap ?: return
        val attributeMap = try {
            getAttributeMap(readableMap)
        } catch (e: JSONException) {
            promise?.reject(ERROR_CODE_DEVICE, e.message)
            return
        }
        createEngageBySailthru(promise)?.setAttributes(attributeMap, object : Sailthru.AttributesHandler {
            override fun onSuccess() {
                promise?.resolve(null)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun removeAttribute(key: String?, promise: Promise?) {
        key ?: return
        createEngageBySailthru(promise)?.removeAttribute(key, object : Sailthru.AttributesHandler {
            override fun onSuccess() {
                promise?.resolve(null)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun clearAttributes(promise: Promise?) {
        createEngageBySailthru(promise)?.clearAttributes(object : Sailthru.AttributesHandler {
            override fun onSuccess() {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun logEvent(name: String?, vars: ReadableMap?) {
        name ?: return
        var varsJson: JSONObject? = null
        if (vars != null) {
            try {
                varsJson = jsonConverter.convertMapToJson(vars)
            } catch (e: JSONException) {
                e.printStackTrace()
            }
        }
        createEngageBySailthru()?.logEvent(name, varsJson)
    }

    override fun setUserId(userId: String?, promise: Promise?) {
        createEngageBySailthru(promise)?.setUserId(userId, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(null)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun setUserEmail(userEmail: String?, promise: Promise?) {
        createEngageBySailthru(promise)?.setUserEmail(userEmail, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(null)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    override fun trackClick(sectionId: String?, url: String?, promise: Promise?) {
        sectionId ?: return
        url ?: return
        try {
            val uri = URI(url)
            createEngageBySailthru(promise)?.trackClick(sectionId, uri, object : Sailthru.TrackHandler {
                override fun onSuccess() {
                    promise?.resolve(true)
                }

                override fun onFailure(error: Exception) {
                    promise?.reject(ERROR_CODE_TRACKING, error.message)
                }
            })
        } catch (e: URISyntaxException) {
            promise?.reject(ERROR_CODE_TRACKING, e.message)
        }
    }

    override fun trackPageview(url: String?, tags: ReadableArray?, promise: Promise?) {
        val uri = try {
            URI(url)
        } catch (e: URISyntaxException) {
            promise?.reject(ERROR_CODE_TRACKING, e.message)
            return
        }
        var convertedTags: List<String?>? = null
        if (tags != null) {
            convertedTags = ArrayList()
            for (i in 0 until tags.size()) {
                convertedTags.add(tags.getString(i))
            }
        }
        createEngageBySailthru(promise)?.trackPageview(uri, convertedTags, object : Sailthru.TrackHandler {
            override fun onSuccess() {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_TRACKING, error.message)
            }
        })
    }

    override fun trackImpression(sectionId: String?, urls: ReadableArray?, promise: Promise?) {
        sectionId ?: return
        var convertedUrls: List<URI>? = null
        if (urls != null) {
            try {
                convertedUrls = ArrayList()
                for (i in 0 until urls.size()) {
                    convertedUrls.add(URI(urls.getString(i)))
                }
            } catch (e: URISyntaxException) {
                promise?.reject(ERROR_CODE_TRACKING, e.message)
                return
            }
        }
        createEngageBySailthru(promise)?.trackImpression(sectionId, convertedUrls, object : Sailthru.TrackHandler {
            override fun onSuccess() {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_TRACKING, error.message)
            }
        })
    }

    override fun setProfileVars(vars: ReadableMap?, promise: Promise?) {
        vars ?: return
        val varsJson = try {
            jsonConverter.convertMapToJson(vars)
        } catch (e: JSONException) {
            promise?.reject(ERROR_CODE_VARS, e.message)
            return
        }
        createEngageBySailthru(promise)?.setProfileVars(varsJson, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_VARS, error.message)
            }
        })
    }

    override fun getProfileVars(promise: Promise?) {
        promise ?: return
        createEngageBySailthru(promise)?.getProfileVars(object : MobileSdk.Handler<JSONObject?> {
            override fun onSuccess(value: JSONObject?) {
                try {
                    val vars = value?.let { jsonConverter.convertJsonToMap(it) }
                    promise.resolve(vars)
                } catch (e: JSONException) {
                    promise.reject(ERROR_CODE_VARS, e.message)
                }
            }

            override fun onFailure(error: Exception) {
                promise.reject(ERROR_CODE_VARS, error.message)
            }
        })
    }

    override fun logPurchase(purchaseMap: ReadableMap?, promise: Promise?) {
        val purchase = getPurchaseInstance(purchaseMap, promise) ?: return
        createEngageBySailthru(promise)?.logPurchase(purchase, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_PURCHASE, error.message)
            }
        })
    }

    override fun logAbandonedCart(purchaseMap: ReadableMap?, promise: Promise?) {
        val purchase = getPurchaseInstance(purchaseMap, promise) ?: return
        createEngageBySailthru(promise)?.logAbandonedCart(purchase, object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_PURCHASE, error.message)
            }
        })
    }

    override fun clearEvents(promise: Promise?) {
        createEngageBySailthru(promise)?.clearEvents(object : MobileSdk.Handler<Void?> {
            override fun onSuccess(value: Void?) {
                promise?.resolve(true)
            }

            override fun onFailure(error: Exception) {
                promise?.reject(ERROR_CODE_DEVICE, error.message)
            }
        })
    }

    //Helper method for instantiating Sailthru
    fun createEngageBySailthru(promise: Promise? = null): Sailthru? = try {
        Sailthru()
    } catch (e: Exception) {
        promise?.reject(ERROR_CODE_KEY,  e.message)
        null
    }

    @VisibleForTesting
    fun getPurchaseInstance(purchaseMap: ReadableMap?, promise: Promise?): Purchase? {
        purchaseMap ?: return null
        return try {
            val purchaseJson = jsonConverter.convertMapToJson(purchaseMap, false)
            val purchaseConstructor = Purchase::class.java.getDeclaredConstructor(JSONObject::class.java)
            purchaseConstructor.isAccessible = true
            purchaseConstructor.newInstance(purchaseJson)
        } catch(e: Exception) {
            promise?.reject(ERROR_CODE_PURCHASE, e.message)
            null
        }
    }

    @VisibleForTesting
    @Throws(JSONException::class)
    fun getAttributeMap(readableMap: ReadableMap): AttributeMap {
        val attributeMapJson = jsonConverter.convertMapToJson(readableMap)
        val attributes = attributeMapJson.getJSONObject("attributes")
        val attributeMap = AttributeMap()
        val mergeRule = MergeRules.entries[attributeMapJson.getInt("mergeRule")]
        attributeMap.setMergeRules(mergeRule)
        attributes.keys().forEach { key ->
            val attribute = attributes.getJSONObject(key)
            convertValue(key, attribute, attributeMap)
        }
        return attributeMap
    }

    private fun convertValue(key: String, attribute: JSONObject, attributeMap: AttributeMap) {
        val attributeType = attribute.getString("type")
        when (attributeType) {
            "string" -> {
                attributeMap.putString(key, attribute.getString("value"))
            }
            "stringArray" -> {
                val array: ArrayList<String> = ArrayList()
                val values = attribute.getJSONArray("value")
                for (i in 0 until values.length()) {
                    array.add(values.get(i) as String)
                }
                attributeMap.putStringArray(key, array)
            }
            "integer" -> {
                attributeMap.putInt(key, attribute.getInt("value"))
            }
            "integerArray" -> {
                val array: ArrayList<Int> = ArrayList()
                val values = attribute.getJSONArray("value")
                for (i in 0 until values.length()) {
                    val j = values.getInt(i)
                    array.add(j)
                }
                attributeMap.putIntArray(key, array)
            }
            "boolean" -> {
                attributeMap.putBoolean(key, attribute.getBoolean("value"))
            }
            "float" -> {
                attributeMap.putFloat(key, attribute.getDouble("value").toFloat())
            }
            "floatArray" -> {
                val array: ArrayList<Float> = ArrayList()
                val values = attribute.getJSONArray("value")
                for (i in 0 until values.length()) {
                    val value = (values.get(i).toString()).toFloat()
                    array.add(value)
                }
                attributeMap.putFloatArray(key, array)
            }
            "date" -> {
                val value = Date(attribute.getLong("value"))
                attributeMap.putDate(key, value)
            }
            "dateArray" -> {
                val array: ArrayList<Date> = ArrayList()
                val values = attribute.getJSONArray("value")
                for (i in 0 until values.length()) {
                    val dateValue = values.getLong(i)
                    val date = Date(dateValue)
                    array.add(date)
                }
                attributeMap.putDateArray(key, array)
            }
        }
    }
}
