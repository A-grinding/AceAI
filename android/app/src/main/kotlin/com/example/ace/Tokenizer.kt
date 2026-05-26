package com.example.ace

import android.content.Context

class Tokenizer(context: Context) {

    private val vocab: Map<String, Int>
    private val unkId = 100
    private val clsId = 101
    private val sepId = 102
    private val maxInputChars = 100

    init {
        val map = mutableMapOf<String, Int>()
        context.assets.open("vocab.txt").bufferedReader().useLines { lines ->
            lines.forEachIndexed { index, line ->
                map[line.trim()] = index
            }
        }
        vocab = map
    }

    fun tokenize(text: String, maxLen: Int = 128): Triple<LongArray, LongArray, LongArray> {
        val words = basicTokenize(text)
        val tokenIds = mutableListOf<Int>()

        for (word in words) {
            val pieces = wordPiece(word)
            for (piece in pieces) {
                tokenIds.add(vocab[piece] ?: unkId)
            }
        }

        // Truncate to fit [CLS] + tokens + [SEP] within maxLen
        val maxTokens = maxLen - 2
        val truncated = if (tokenIds.size > maxTokens) tokenIds.subList(0, maxTokens) else tokenIds

        val inputIds = LongArray(maxLen)
        val attentionMask = LongArray(maxLen)
        val tokenTypeIds = LongArray(maxLen)

        inputIds[0] = clsId.toLong()
        attentionMask[0] = 1L

        truncated.forEachIndexed { i, id ->
            inputIds[i + 1] = id.toLong()
            attentionMask[i + 1] = 1L
        }

        val sepPos = truncated.size + 1
        inputIds[sepPos] = sepId.toLong()
        attentionMask[sepPos] = 1L

        return Triple(inputIds, attentionMask, tokenTypeIds)
    }

    private fun basicTokenize(text: String): List<String> {
        return text.lowercase()
            .replace(Regex("[^a-z0-9\\s']"), " ")
            .trim()
            .split(Regex("\\s+"))
            .filter { it.isNotEmpty() }
    }

    private fun wordPiece(word: String): List<String> {
        if (word.length > maxInputChars) return listOf("[UNK]")

        val pieces = mutableListOf<String>()
        var start = 0

        while (start < word.length) {
            var end = word.length
            var found: String? = null

            while (start < end) {
                val substr = if (start == 0) word.substring(start, end)
                             else "##" + word.substring(start, end)
                if (vocab.containsKey(substr)) {
                    found = substr
                    break
                }
                end--
            }

            if (found == null) return listOf("[UNK]")

            pieces.add(found)
            start = end
        }

        return pieces
    }
}