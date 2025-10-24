package com.alpinnz.dfdkotlinapp

import android.content.Intent
import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.alpinnz.dfdkotlinapp.ui.theme.DFDKotlinAppTheme
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            DFDKotlinAppTheme {
                val scope = rememberCoroutineScope()
                var isLoading by remember { mutableStateOf(false) }
                var errorMessage by remember { mutableStateOf<String?>(null) }

                Scaffold(modifier = Modifier.fillMaxSize()) { innerPadding ->
                    Box(
                        modifier = Modifier
                            .padding(innerPadding)
                            .fillMaxSize(),
                        contentAlignment = Alignment.Center
                    ) {
                        if (isLoading) {
                            Column(
                                horizontalAlignment = Alignment.CenterHorizontally
                            ) {
                                CircularProgressIndicator()
                                Spacer(modifier = Modifier.height(16.dp))
                                Text("Loading Workout Feature...")
                            }
                        } else {
                            Button(onClick = {
                                isLoading = true
                                errorMessage = null

                                scope.launch {
                                    try {
                                        // Simulasi delay (misalnya waktu loading modul)
                                        delay(1500)

                                        val intent = Intent().setClassName(
                                            this@MainActivity,
                                            "com.alpinnz.dfdkotlinapp.feature_workout.WorkoutActivity"
                                        )
                                        startActivity(intent)
                                        isLoading = false
                                    } catch (e: Exception) {
                                        Log.e("DynamicFeature", "Failed to open feature: ${e.message}")
                                        errorMessage = "Gagal membuka fitur: ${e.message}"
                                        isLoading = false
                                    }
                                }
                            }) {
                                Text("Open Workout Feature")
                            }
                        }

                        // 🔔 tampilkan error jika ada
                        errorMessage?.let { message ->
                            Snackbar(
                                modifier = Modifier
                                    .align(Alignment.BottomCenter)
                                    .padding(16.dp)
                            ) {
                                Text(message)
                            }
                        }
                    }
                }
            }
        }
    }
}
