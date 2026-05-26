package com.example.ace

import ai.onnxruntime.*
import android.content.Context
import java.nio.LongBuffer

object EmbeddingHelper {

    private var env: OrtEnvironment? = null
    private var session: OrtSession? = null
    private var tokenizer: Tokenizer? = null

    fun init(context: Context) {
        if (env != null) return

        env = OrtEnvironment.getEnvironment()

        val modelBytes = context.assets.open("model.onnx").readBytes()
        session = env!!.createSession(modelBytes)

        tokenizer = Tokenizer(context)
    }

    fun embed(text: String): FloatArray {
        val env = env ?: error("EmbeddingHelper not initialized")
        val session = session ?: error("EmbeddingHelper not initialized")
        val tokenizer = tokenizer ?: error("Tokenizer not initialized")

        val maxLen = 128
        val (inputIds, attentionMask, tokenTypeIds) = tokenizer.tokenize(text, maxLen)

        val shape = longArrayOf(1, maxLen.toLong())

        val inputIdsTensor = OnnxTensor.createTensor(
            env, LongBuffer.wrap(inputIds), shape
        )
        val attentionMaskTensor = OnnxTensor.createTensor(
            env, LongBuffer.wrap(attentionMask), shape
        )
        val tokenTypeIdsTensor = OnnxTensor.createTensor(
            env, LongBuffer.wrap(tokenTypeIds), shape
        )

        val inputs = mapOf(
            "input_ids" to inputIdsTensor,
            "attention_mask" to attentionMaskTensor,
            "token_type_ids" to tokenTypeIdsTensor
        )

        val output = session.run(inputs)

        // Get token embeddings from first output [1, seqLen, 384]
        val tokenEmbeddings = (output[0].value as Array<*>)
        val batchFirst = tokenEmbeddings[0] as Array<*>

        val embeddingDim = 384
        val seqLen = maxLen

        // Mean pooling over non-padding tokens
        val pooled = FloatArray(embeddingDim)
        var tokenCount = 0

        for (t in 0 until seqLen) {
            if (attentionMask[t] == 1L) {
                val tokenVec = batchFirst[t] as FloatArray
                for (d in 0 until embeddingDim) {
                    pooled[d] += tokenVec[d]
                }
                tokenCount++
            }
        }

        if (tokenCount > 0) {
            for (d in 0 until embeddingDim) {
                pooled[d] /= tokenCount.toFloat()
            }
        }

        // L2 normalize
        return l2Normalize(pooled)
    }

    private fun l2Normalize(vector: FloatArray): FloatArray {
        val norm = Math.sqrt(vector.map { it * it }.sum().toDouble()).toFloat()
        return if (norm > 0f) FloatArray(vector.size) { vector[it] / norm } else vector
    }
}