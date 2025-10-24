package com.alpinnz.dfdkotlinapp.feature_nutrition

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

class NutritionActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            Surface(modifier = Modifier.fillMaxSize()) {
                Column(
                    modifier = Modifier.fillMaxSize(),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text("🥗 Nutrition Feature")
                    Spacer(Modifier.height(16.dp))
                    Text("Track calories and meal plans easily!")
                    Spacer(Modifier.height(32.dp))
                    Button(onClick = { finish() }) {
                        Text("Back")
                    }
                }
            }
        }
    }
}
