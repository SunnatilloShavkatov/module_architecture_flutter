package uz.plugin.platform_methods

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse

/** Run with `./gradlew :platform_methods:testDebugUnitTest` in `example/android/`. No engine is attached here. */
internal class PlatformMethodsApiTest {
    private val errors = mutableListOf<String>()
    private val callback = object : PlatformMethodsApi.ResultCallback {
        override fun onResult(value: String?) = error("Expected an error")

        override fun onError(code: String, message: String?, details: String?) {
            errors += code
        }
    }

    @Test
    fun isReviewAvailable_notAttached_returnsFalse() = assertFalse(PlatformMethodsApi.isReviewAvailable())

    @Test
    fun calls_notAttached_failWithNotAttached() {
        PlatformMethodsApi.getDeviceId(callback)
        PlatformMethodsApi.requestReview(callback)
        PlatformMethodsApi.openStoreListing(callback)

        assertEquals(List(3) { "ERROR_NOT_ATTACHED" }, errors)
    }
}
