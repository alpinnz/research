package com.alpinnz.dfdkotlinapp

import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ProgressIndicatorDefaults
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.alpinnz.dfdkotlinapp.ui.theme.DFDKotlinAppTheme
import com.google.android.play.core.splitinstall.*
import com.google.android.play.core.splitinstall.model.SplitInstallSessionStatus
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
class MainActivity : ComponentActivity() {

    private lateinit var splitInstallManager: SplitInstallManager
    private var currentModule: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        splitInstallManager = SplitInstallManagerFactory.create(this)

        setContent {
            DFDKotlinAppTheme {
                val scope = rememberCoroutineScope()
                var statusMessage by remember { mutableStateOf("Ready") }
                var isLoading by remember { mutableStateOf(false) }
                var progress by remember { mutableStateOf(0f) }

                // Listener realtime untuk status instalasi modul dinamis
                val listener = remember {
                    SplitInstallStateUpdatedListener { state ->
                        runOnUiThread {
                            when (state.status()) {
                                SplitInstallSessionStatus.DOWNLOADING -> {
                                    isLoading = true
                                    val total = state.totalBytesToDownload()
                                    val downloaded = state.bytesDownloaded()
                                    progress = if (total > 0) downloaded.toFloat() / total else 0f
                                    statusMessage =
                                        "📦 Downloading ${currentModule ?: ""} ${(progress * 100).toInt()}%"
                                }

                                SplitInstallSessionStatus.INSTALLING -> {
                                    isLoading = true
                                    statusMessage = "⚙️ Installing ${currentModule ?: ""}..."
                                }

                                SplitInstallSessionStatus.INSTALLED -> {
                                    isLoading = false
                                    progress = 1f
                                    statusMessage = "✅ Installed ${currentModule ?: ""}"
                                    openFeatureActivity(currentModule)
                                }

                                SplitInstallSessionStatus.FAILED -> {
                                    isLoading = false
                                    progress = 0f
                                    statusMessage =
                                        "❌ Installation failed (${state.errorCode()})"
                                }

                                SplitInstallSessionStatus.CANCELED -> {
                                    TODO()
                                }

                                SplitInstallSessionStatus.CANCELING -> {
                                    TODO()
                                }

                                SplitInstallSessionStatus.DOWNLOADED -> {
                                    TODO()
                                }

                                SplitInstallSessionStatus.PENDING -> {
                                    TODO()
                                }

                                SplitInstallSessionStatus.REQUIRES_USER_CONFIRMATION -> {
                                    TODO()
                                }

                                SplitInstallSessionStatus.UNKNOWN -> {
                                    TODO()
                                }
                            }
                        }
                    }
                }

                DisposableEffect(Unit) {
                    splitInstallManager.registerListener(listener)
                    onDispose { splitInstallManager.unregisterListener(listener) }
                }

                Scaffold(
                    topBar = {
                        CenterAlignedTopAppBar(
                            title = { Text("🏗️ DFD Kotlin App") }
                        )
                    }
                ) { innerPadding ->
                    Column(
                        modifier = Modifier
                            .padding(innerPadding)
                            .fillMaxSize()
                            .padding(24.dp),
                        verticalArrangement = Arrangement.Center,
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Text(statusMessage)
                        Spacer(Modifier.height(16.dp))

                        // Fitur on-demand
                        FeatureButton(
                            "🏋️ Workout Feature",
                            isLoading
                        ) { handleFeature(scope, "feature_workout") }

                        FeatureButton(
                            "🥗 Nutrition Feature",
                            isLoading
                        ) { handleFeature(scope, "feature_nutrition") }

                        FeatureButton(
                            "⭐ Premium Feature",
                            isLoading
                        ) { handleFeature(scope, "feature_premium") }

                        // 💡 Fitur install-time (selalu ada)
                        FeatureButton(
                            "💡 Tips Feature (Pre-installed)",
                            isLoading = false
                        ) {
                            openFeatureActivity("com.alpinnz.dfdkotlinapp.feature_tips.TipsActivity")
                        }

                        Spacer(Modifier.height(24.dp))

                        // Indikator loading download
                        if (isLoading) {
                            CircularProgressIndicator(
                                progress = { progress },
                                color = ProgressIndicatorDefaults.circularColor,
                                strokeWidth = ProgressIndicatorDefaults.CircularStrokeWidth,
                                trackColor = ProgressIndicatorDefaults.circularIndeterminateTrackColor,
                                strokeCap = ProgressIndicatorDefaults.CircularDeterminateStrokeCap,
                            )
                            Spacer(Modifier.height(8.dp))
                            Text("${(progress * 100).toInt()}%")
                        }
                    }
                }
            }
        }
    }

    private fun handleFeature(scope: CoroutineScope, moduleName: String) {
        currentModule = moduleName
        if (splitInstallManager.installedModules.contains(moduleName)) {
            openFeatureActivity(moduleName)
        } else {
            startInstall(scope, moduleName)
        }
    }

    private fun startInstall(scope: CoroutineScope, moduleName: String) {
        val request = SplitInstallRequest.newBuilder().addModule(moduleName).build()
        splitInstallManager.startInstall(request)
            .addOnSuccessListener {
                scope.launch {
                    Toast.makeText(
                        this@MainActivity,
                        "Installing $moduleName...",
                        Toast.LENGTH_SHORT
                    ).show()
                }
            }
            .addOnFailureListener {
                scope.launch {
                    Toast.makeText(
                        this@MainActivity,
                        "Error: ${it.message}",
                        Toast.LENGTH_LONG
                    ).show()
                }
            }
    }

    private fun openFeatureActivity(moduleName: String?) {
        val className = when (moduleName) {
            "feature_workout" -> "com.alpinnz.dfdkotlinapp.feature_workout.WorkoutActivity"
            "feature_nutrition" -> "com.alpinnz.dfdkotlinapp.feature_nutrition.NutritionActivity"
            "feature_premium" -> "com.alpinnz.dfdkotlinapp.feature_premium.PremiumActivity"
            else -> moduleName // langsung className untuk tips
        }

        try {
            startActivity(Intent().setClassName(this, className!!))
        } catch (e: Exception) {
            Toast.makeText(this, "Error: ${e.message}", Toast.LENGTH_LONG).show()
            Log.e("DynamicFeature", e.toString())
        }
    }
}

@Composable
fun FeatureButton(title: String, isLoading: Boolean, onClick: () -> Unit) {
    Button(
        onClick = onClick,
        enabled = !isLoading,
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 6.dp)
    ) {
        Text(title)
    }
}
