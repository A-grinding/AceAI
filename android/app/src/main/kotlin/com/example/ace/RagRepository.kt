package com.example.ace

import android.content.Context
import org.json.JSONArray

object RagRepository {

    // Loaded once at startup, kept in memory
    private var cachedChunks: List<Chunk>? = null

    fun init(context: Context) {
        if (cachedChunks != null) return

        val inputStream = context.assets.open("embedChunks.json")
        val json = inputStream.bufferedReader().use { it.readText() }
        val jsonArray = JSONArray(json)
        val chunks = mutableListOf<Chunk>()

        for (i in 0 until jsonArray.length()) {
            val obj = jsonArray.getJSONObject(i)
            val text = obj.getString("text")
            chunks.add(Chunk(text, emptyList()))
        }

        // Pre-compute embeddings for all chunks once at startup
        val embedded = chunks.map { chunk ->
            val embedding = EmbeddingHelper.embed(chunk.text)
            Chunk(chunk.text, embedding.toList())
        }

        cachedChunks = embedded
    }

    fun answer(context: Context, userQuery: String): String {
        val chunks = cachedChunks ?: run {
            init(context)
            cachedChunks!!
        }

        val queryEmbedding = EmbeddingHelper.embed(userQuery)

        val topChunks = chunks
            .map { chunk ->
                val sim = RagUtils.cosineSimilarity(
                    queryEmbedding,
                    chunk.embedding.toFloatArray()
                )
                Pair(chunk, sim)
            }
            .sortedByDescending { it.second }
            .take(2)
            .map { it.first }

        // Return top chunks joined as plain readable text
        return topChunks.joinToString("\n\n") { it.text }
    }
}