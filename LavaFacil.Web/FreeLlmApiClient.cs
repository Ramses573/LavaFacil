using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Net.Http.Json;
using System.Text.Json;
using System.Threading.Tasks;

namespace LavaFacil.Web
{
    // ---- DTOs (public, fuera de la clase para fácil acceso) ----

    public sealed class ChatMessage
    {
        public string Role { get; set; }          // "system" | "user" | "assistant" | "tool"
        public string Content { get; set; }
        public string Name { get; set; }          // para role="function"
        public string ToolCallId { get; set; }    // para role="tool"
    }

    public sealed class ToolDefinition
    {
        public string Type { get; set; } = "function";
        public FunctionDefinition Function { get; set; }
    }

    public sealed class FunctionDefinition
    {
        public string Name { get; set; }
        public string Description { get; set; }
        public object Parameters { get; set; }    // JSON Schema object
    }

    public sealed class ChatCompletionResult
    {
        public string Content { get; set; }
        public string FinishReason { get; set; }
        public string Model { get; set; }
        public List<ToolCall> ToolCalls { get; set; } = new();
    }

    public sealed class ToolCall
    {
        public string Id { get; set; }
        public string Type { get; set; }
        public string FunctionName { get; set; }
        public string FunctionArguments { get; set; }  // JSON string
    }

    /// <summary>
    /// Cliente ligero para llamar a FreeLLMAPI (http://localhost:31415/v1)
    /// compatible con OpenAI Chat Completions API.
    /// </summary>
    public sealed class FreeLlmApiClient : IDisposable
    {
        private readonly HttpClient _http;
        private readonly string _baseUrl;
        private readonly string _apiKey;

        public FreeLlmApiClient(string baseUrl = "http://localhost:31415/v1", string apiKey = null)
        {
            _baseUrl = baseUrl.TrimEnd('/');
            _apiKey = apiKey ?? "freellmapi-f6c8d881abe3e8538094d42f0fa7fb0214f88787f11b5a11";

            _http = new HttpClient { BaseAddress = new Uri(_baseUrl + "/") };
            _http.DefaultRequestHeaders.Authorization =
                new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", _apiKey);
        }

        /// <summary>
        /// Envía un chat completion simple (sin tools).
        /// </summary>
        public async Task<string> ChatAsync(
            string model,
            string userMessage,
            string systemMessage = null,
            int maxTokens = 2000,
            double temperature = 0.3,
            double topP = 1.0)
        {
            var messages = new List<object>();

            if (!string.IsNullOrWhiteSpace(systemMessage))
                messages.Add(new { role = "system", content = systemMessage });

            messages.Add(new { role = "user", content = userMessage });

            var payload = new
            {
                model,
                messages,
                max_tokens = maxTokens,
                temperature,
                top_p = topP
            };

            var response = await _http.PostAsJsonAsync("chat/completions", payload);
            response.EnsureSuccessStatusCode();

            using var doc = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
            return doc.RootElement
                .GetProperty("choices")[0]
                .GetProperty("message")
                .GetProperty("content")
                .GetString();
        }

        /// <summary>
        /// Envía chat completion con tool calling (function calling).
        /// </summary>
        public async Task<ChatCompletionResult> ChatWithToolsAsync(
            string model,
            List<ChatMessage> messages,
            List<ToolDefinition> tools,
            string toolChoice = "auto",
            int maxTokens = 2000,
            double temperature = 0.3)
        {
            var payload = new
            {
                model,
                messages,
                tools,
                tool_choice = toolChoice,
                max_tokens = maxTokens,
                temperature
            };

            var response = await _http.PostAsJsonAsync("chat/completions", payload);
            response.EnsureSuccessStatusCode();

            using var doc = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
            var choice = doc.RootElement.GetProperty("choices")[0];
            var message = choice.GetProperty("message");

            var result = new ChatCompletionResult
            {
                Content = message.TryGetProperty("content", out var c) ? c.GetString() : null,
                FinishReason = choice.GetProperty("finish_reason").GetString(),
                Model = doc.RootElement.GetProperty("model").GetString()
            };

            if (message.TryGetProperty("tool_calls", out var toolCalls))
            {
                foreach (var tc in toolCalls.EnumerateArray())
                {
                    result.ToolCalls.Add(new ToolCall
                    {
                        Id = tc.GetProperty("id").GetString(),
                        Type = tc.GetProperty("type").GetString(),
                        FunctionName = tc.GetProperty("function").GetProperty("name").GetString(),
                        FunctionArguments = tc.GetProperty("function").GetProperty("arguments").GetString()
                    });
                }
            }

            return result;
        }

        /// <summary>
        /// Lista modelos disponibles en FreeLLMAPI.
        /// </summary>
        public async Task<List<string>> ListModelsAsync()
        {
            var response = await _http.GetAsync("models");
            response.EnsureSuccessStatusCode();

            using var doc = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
            var models = new List<string>();

            foreach (var item in doc.RootElement.GetProperty("data").EnumerateArray())
            {
                if (item.TryGetProperty("id", out var id))
                    models.Add(id.GetString());
            }
            return models;
        }

        public void Dispose() => _http?.Dispose();
    }
}