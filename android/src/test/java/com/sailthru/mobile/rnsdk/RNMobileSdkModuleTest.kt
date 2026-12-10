package com.sailthru.mobile.rnsdk

import android.app.Activity
import android.location.Location
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.sailthru.mobile.rnsdk.ErrorCodes.Companion.ERROR_CODE_DEVICE
import com.sailthru.mobile.sdk.MobileSdk
import org.junit.Before
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.mockito.ArgumentCaptor
import org.mockito.Captor
import org.mockito.Mock
import org.mockito.MockedConstruction
import org.mockito.Mockito.mockConstruction
import org.mockito.Mockito.never
import org.mockito.junit.MockitoJUnitRunner
import org.mockito.kotlin.*

@RunWith(MockitoJUnitRunner.Silent::class)
class RNMobileSdkModuleTest {
    @Mock
    private lateinit var mockContext: ReactApplicationContext

    @Mock
    private lateinit var sdkConstruction: MockedConstruction<MobileSdk>

    @Captor
    private lateinit var voidHandlerCaptor: ArgumentCaptor<MobileSdk.Handler<Void?>>

    @Captor
    private lateinit var stringHandlerCaptor: ArgumentCaptor<MobileSdk.Handler<String?>>

    private lateinit var sdk: MobileSdk

    private lateinit var rnMobileSdkModule: RNMobileSdkModule

    @Before
    fun setup() {
        rnMobileSdkModule = RNMobileSdkModule(mockContext)

        sdk = sdkConstruction.constructed()[0]
    }

    @Test
    fun testConstructor() {
        var setWrapperInfoCalled = false
        mockObject(RNMobileSdkModule.Companion) {
            on { setWrapperInfo() } doAnswer { setWrapperInfoCalled = true }
        }.use {
            RNMobileSdkModule(mockContext)
        }
        assertTrue(setWrapperInfoCalled)
    }

    @Test
    fun testUpdateLocation() {
        val latitude = 10.0
        val longitude = 15.0
        mockConstruction(Location::class.java).use { staticLocation ->
            rnMobileSdkModule.updateLocation(latitude, longitude)
            val location = staticLocation.constructed()[0]
            verify(location).latitude = latitude
            verify(location).longitude = longitude
            verify(sdk).updateLocation(location)
        }
    }

    @Test
    fun testRegisterForPushNotifications() {
        val activity: Activity = mock()

        // Mock behaviour
        doReturn(activity).whenever(mockContext).currentActivity
        rnMobileSdkModule.registerForPushNotifications()
        verify(sdk).requestNotificationPermission(activity)
    }

    @Test
    fun testRegisterForPushNotificationsNoActivity() {
        // Mock behaviour
        doReturn(null).whenever(mockContext).currentActivity
        rnMobileSdkModule.registerForPushNotifications()
        verify(sdk, never()).requestNotificationPermission(any(), any(), any())
    }

    @Test
    fun testSyncNotificationSettings() {
        rnMobileSdkModule.syncNotificationSettings()
        verify(sdk).syncNotificationSettings()
    }

    @Test
    fun testGetDeviceID() {
        // Setup variables
        val deviceID = "device ID"
        val errorMessage = "error message"
        val promise: Promise = mock()
        val error: Exception = mock()

        // Mock methods
        doReturn(errorMessage).whenever(error).message

        // Start test
        rnMobileSdkModule.getDeviceID(promise)

        // Capture handler for verification
        verify(sdk).getDeviceId(capture(stringHandlerCaptor))
        val sdkHandler = stringHandlerCaptor.value

        // Test success
        sdkHandler.onSuccess(deviceID)
        verify(promise).resolve(deviceID)

        // Test failure
        sdkHandler.onFailure(error)
        verify(promise).reject(ERROR_CODE_DEVICE, errorMessage)
    }

    @Test
    fun testSetInAppNotificationsEnabled() {
        // Initiate test
        rnMobileSdkModule.setInAppNotificationsEnabled(true)

        // Verify result
        verify(sdk).setInAppNotificationsEnabled(true)
    }

    @Test
    fun testSeGeoIPTrackingEnabledWithPromise() {
        // Create input
        val promise: Promise = mock()
        val error: Exception = mock()

        // Initiate test
        rnMobileSdkModule.setGeoIPTrackingEnabled(false, promise)

        // Verify result
        verify(sdk).setGeoIpTrackingEnabled(eq(false), capture(voidHandlerCaptor))
        val clearHandler = voidHandlerCaptor.value

        // Test success handler
        clearHandler.onSuccess(null)
        verify(promise).resolve(true)

        // Setup error
        val errorMessage = "error message"
        doReturn(errorMessage).whenever(error).message

        // Test error handler
        clearHandler.onFailure(error)
        verify(promise).reject(ERROR_CODE_DEVICE, errorMessage)
    }
}
