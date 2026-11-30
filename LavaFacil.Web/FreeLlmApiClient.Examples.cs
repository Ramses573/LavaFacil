using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace LavaFacil.Web
{
    /// <summary>
    /// Ejemplos de uso de FreeLlmApiClient.
    /// Copia/pega en tu código donde lo necesites.
    /// </summary>
    public static class FreeLlmApiExamples
    {
        private const string DefaultModel = "deepseek-v4-flash";

        /// <summary>
        /// Chat simple: pregunta-respuesta.
        /// </summary>
        public static async Task<string> PreguntarAsync(string pregunta, string systemPrompt = null)
        {
            using var client = new FreeLlmApiClient();
            return await client.ChatAsync(DefaultModel, pregunta, systemPrompt);
        }

        /// <summary>
        /// Genera código C# (ej: un SP, un endpoint, una entidad).
        /// </summary>
        public static async Task<string> GenerarCodigoAsync(string descripcion, string lenguaje = "C#")
        {
            var prompt = $@"Genera código {lenguaje} limpio y compilable para:
{descripcion}

Requisitos:
- Usa async/await para I/O
- Manejo de errores básico
- Comentarios XML en miembros públicos
- Sin dependencias externas extrañas";

            return await PreguntarAsync(prompt, "Eres un desarrollador .NET senior especializado en Clean Architecture.");
        }

        /// <summary>
        /// Chat con tool calling: el modelo decide llamar una función.
        /// </summary>
        public static async Task<ChatCompletionResult> ChatConHerramientasAsync(
            string userMessage,
            List<ToolDefinition> tools)
        {
            using var client = new FreeLlmApiClient();
            var messages = new List<ChatMessage>
            {
                new ChatMessage { Role = "user", Content = userMessage }
            };
            return await client.ChatWithToolsAsync(DefaultModel, messages, tools);
        }

        /// <summary>
        /// Lista modelos disponibles en tu FreeLLMAPI local.
        /// </summary>
        public static async Task<List<string>> VerModelosDisponiblesAsync()
        {
            using var client = new FreeLlmApiClient();
            return await client.ListModelsAsync();
        }

        // ---- Ejemplo de tool: consulta a BD ----
        public static ToolDefinition ToolConsultarVentas =
            new ToolDefinition
            {
                Function = new FunctionDefinition
                {
                    Name = "consultar_ventas",
                    Description = "Obtiene ventas por rango de fechas",
                    Parameters = new
                    {
                        type = "object",
                        properties = new
                        {
                            desde = new { type = "string", format = "date", description = "Fecha inicio (YYYY-MM-DD)" },
                            hasta = new { type = "string", format = "date", description = "Fecha fin (YYYY-MM-DD)" }
                        },
                        required = new[] { "desde", "hasta" }
                    }
                }
            };
    }
}