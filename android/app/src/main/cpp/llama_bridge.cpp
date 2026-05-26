#include "llama.h"
#include <string>
#include <vector>
#include <cstdio>

static llama_model * model = nullptr;
static llama_context * ctx = nullptr;

void init_model(const char * model_path) {
    if (model != nullptr) return;

    llama_backend_init();

    llama_model_params model_params = llama_model_default_params();
    model = llama_model_load_from_file(model_path, model_params);

    llama_context_params ctx_params = llama_context_default_params();

    // 🔥 CRITICAL FIXES
    ctx_params.n_ctx = 512;        // reduce context (important for mobile)
    ctx_params.n_batch = 64;      // safe batch size
    ctx_params.n_threads = 4;      // adjust based on device
    ctx_params.n_threads_batch = 4;

    ctx = llama_init_from_model(model, ctx_params);
}

std::string run_inference(const std::string & model_path, const std::string & user_prompt) {

    init_model(model_path.c_str());

    const llama_vocab * vocab = llama_model_get_vocab(model);

    // 🔥 Proper chat prompt (TinyLLaMA expects this)
    std::string prompt =
        "<|system|>\nYou are a helpful assistant.\n"
        "<|user|>\n" + user_prompt + "\n"
        "<|assistant|>\n";

    // 🔥 Tokenize
    std::vector<llama_token> tokens(prompt.size() + 1);

    int n_tokens = llama_tokenize(
        vocab,
        prompt.c_str(),
        prompt.size(),
        tokens.data(),
        tokens.size(),
        true,
        true
    );

    tokens.resize(n_tokens);

    // 🔥 Feed prompt tokens safely
    for (int i = 0; i < 20; i++) {
        llama_batch batch = llama_batch_get_one(&tokens[i], 1);

        if (llama_decode(ctx, batch) != 0) {
            return "Decode error (prompt)";
        }
    }

    std::string result;

    // 🔥 Generate response
    for (int i = 0; i < 100; i++) {

        const float * logits = llama_get_logits_ith(ctx, -1);
        int vocab_size = llama_vocab_n_tokens(vocab);

        // 🔥 Greedy sampling
        int best_token = 0;
        float best_score = logits[0];

        for (int j = 1; j < vocab_size; j++) {
            if (logits[j] > best_score) {
                best_score = logits[j];
                best_token = j;
            }
        }

        printf("Generated token: %d\n", best_token);

        if (best_token == llama_vocab_eos(vocab)) break;

        // 🔥 Convert token → text
        char buffer[128];
        int n = llama_token_to_piece(
            vocab,
            best_token,
            buffer,
            sizeof(buffer),
            0,
            false
        );

        if (n > 0) {
            result += std::string(buffer, n);
        }

        // 🔥 Feed token back safely
        llama_batch batch = llama_batch_get_one(&best_token, 1);

        if (llama_decode(ctx, batch) != 0) {
            return "Decode error (generation)";
        }
    }

    if (result.empty()) {
        return "⚠️ Model generated empty response";
    }

    return result;
}