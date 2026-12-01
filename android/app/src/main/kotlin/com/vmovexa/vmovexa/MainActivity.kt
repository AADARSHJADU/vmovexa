package com.vmovexa.vmovexa

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val locationChannel = "com.vmovexa.vmovexa/location"
    private val locationPermCode = 9012
    private var pendingLocationResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, locationChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "getCurrentLocation") {
                    if (pendingLocationResult != null) {
                        result.error("BUSY", "Location request already in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingLocationResult = result
                    requestOrFetchLocation()
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
        val coarse = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
        return fine == PackageManager.PERMISSION_GRANTED || coarse == PackageManager.PERMISSION_GRANTED
    }

    private fun requestOrFetchLocation() {
        if (!hasLocationPermission()) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                locationPermCode
            )
            return
        }
        fetchCurrentLocation()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == locationPermCode) {
            if (hasLocationPermission()) {
                fetchCurrentLocation()
            } else {
                pendingLocationResult?.error("PERMISSION_DENIED", "Location permission denied", null)
                pendingLocationResult = null
            }
        }
    }

    @Suppress("MissingPermission")
    private fun fetchCurrentLocation() {
        val result = pendingLocationResult ?: return
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (locationManager == null) {
            pendingLocationResult = null
            result.error("UNAVAILABLE", "Location service unavailable", null)
            return
        }

        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER
        )

        var bestLast: Location? = null
        for (p in providers) {
            try {
                if (locationManager.isProviderEnabled(p)) {
                    val loc = locationManager.getLastKnownLocation(p)
                    if (loc != null && (bestLast == null || loc.time > bestLast.time)) {
                        bestLast = loc
                    }
                }
            } catch (_: SecurityException) {
            } catch (_: Exception) {
            }
        }

        // Return recent cached location immediately if less than 2 minutes old
        val twoMinMs = 2 * 60 * 1000L
        if (bestLast != null && (System.currentTimeMillis() - bestLast.time) < twoMinMs) {
            pendingLocationResult = null
            result.success(mapOf("lat" to bestLast.latitude, "lng" to bestLast.longitude))
            return
        }

        val activeProvider = when {
            safeIsEnabled(locationManager, LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
            safeIsEnabled(locationManager, LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
            else -> null
        }

        if (activeProvider == null) {
            if (bestLast != null) {
                pendingLocationResult = null
                result.success(mapOf("lat" to bestLast.latitude, "lng" to bestLast.longitude))
            } else {
                pendingLocationResult = null
                result.error("GPS_DISABLED", "Location services are disabled", null)
            }
            return
        }

        val handler = Handler(Looper.getMainLooper())
        var completed = false

        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (completed) return
                completed = true
                handler.removeCallbacksAndMessages(null)
                try {
                    locationManager.removeUpdates(this)
                } catch (_: Exception) {}
                pendingLocationResult = null
                result.success(mapOf("lat" to location.latitude, "lng" to location.longitude))
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
        }

        try {
            locationManager.requestLocationUpdates(activeProvider, 0L, 0f, listener, Looper.getMainLooper())
        } catch (_: Exception) {
        }

        handler.postDelayed({
            if (completed) return@postDelayed
            completed = true
            try {
                locationManager.removeUpdates(listener)
            } catch (_: Exception) {}
            pendingLocationResult = null
            if (bestLast != null) {
                result.success(mapOf("lat" to bestLast.latitude, "lng" to bestLast.longitude))
            } else {
                result.error("TIMEOUT", "Could not acquire GPS fix in time", null)
            }
        }, 7000L)
    }

    private fun safeIsEnabled(lm: LocationManager, provider: String): Boolean {
        return try {
            lm.isProviderEnabled(provider)
        } catch (_: Exception) {
            false
        }
    }
}
