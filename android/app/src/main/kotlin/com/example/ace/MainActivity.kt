package com.example.ace

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {

    private val CHANNEL = "llama_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize embedding model and tokenizer
        EmbeddingHelper.init(this)

        // Pre-load and pre-embed all chunks in background at startup
        thread {
            RagRepository.init(this)
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->

                if (call.method == "generate") {

                    val userQuery = call.argument<String>("prompt") ?: ""

                    thread {
                        try {
                            // Pure RAG — no LLM, just find and return top matching chunks
                            val answer = RagRepository.answer(this, userQuery)

                            runOnUiThread {
                                result.success(answer)
                            }

                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("RAG_ERROR", e.message, null)
                            }
                        }
                    }

                } else {
                    result.notImplemented()
                }
            }
    }
}