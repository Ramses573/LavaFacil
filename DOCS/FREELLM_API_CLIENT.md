# FreeLlmApiClient — Uso de DeepSeek y otros modelos vía FreeLLMAPI

> Cliente `HttpClient` tipado para `http://localhost:31415/v1` (OpenAI-compatible).
> Permite usar **DeepSeek**, **Gemini**, **Mistral**, **Kilo**, etc. desde código C# sin pasar por OpenCode.

---

## 1. Requisitos

- **FreeLLMAPI corriendo** en `http://localhost:31415` (app de escritorio abierta).
- **API Key unificada** (la ves en el dashboard → Keys):  
  `freellmapi-f6c8d881abe3e8538094d42f0fa7fb0214f88787f11b5a11`
- **Modelos con key válida** (healthy en dashboard):
  - DeepSeek (`inferbase`) → `deepseek-v4-flash`, `deepseek-v4-flash-0731`
  - Google (`google`) → `gemini-3.8-flash`, `gemini-3.7-flash`
  - Mistral (`mistral`) → `mistral-large-4`, `mistral-code`
  - Kilo (`kilo`) → `kilo-auto` (keyless)

---

## 2. Instalación

Los archivos ya están en el proyecto:

```
LavaFacil.Web/
├── FreeLlmApiClient.cs          # Cliente principal
├── FreeLlmApiClient.Examples.cs # Ejemplos listos para copiar
```

**Compila sin errores** (`dotnet build -c Release` → 0 errores, solo warnings de nullability).

---

## 3. Uso básico

### 3.1 Chat simple (pregunta-respuesta)

```csharp
using var client = new FreeLlmApiClient(); // usa defaults: localhost:31415/v1 + unified key

string respuesta = await client.ChatAsync(
    model: "deepseek-v4-flash",           // o gemini-3.8-flash, mistral-large-4, etc.
    userMessage: "Genera un SP para ventas por mes",
    systemMessage: "Eres un DBA experto en SQL Server. Código limpio con parámetros y ejemplos.",
    maxTokens: 2000,
    temperature: 0.3
);

Console.WriteLine(respuesta);
```

### 3.2 Generar código C# / SQL / etc.

```csharp
string codigo = await FreeLlmApiExamples.GenerarCodigoAsync(
    "Un endpoint ASP.NET Core que recibe un JSON y lo guarda en SQL Server",
    "C#"
);
```

### 3.3 Listar modelos disponibles

```csharp
var modelos = await FreeLlmApiExamples.VerModelosDisponiblesAsync();
// Devuelve: ["auto", "fusion", "gemini-3.8-flash", "deepseek-v4-flash", ...]
```

---

## 4. Tool Calling (Function Calling)

Permite que el modelo **llame a tus funciones** (consultar BD, calcular, etc.).

```csharp
using var client = new FreeLlmApiClient();

var tools = new List<ToolDefinition> { FreeLlmApiExamples.ToolConsultarVentas };

var result = await client.ChatWithToolsAsync(
    model: "deepseek-v4-flash",
    messages: new List<ChatMessage>
    {
        new ChatMessage { Role = "user", Content = "Ventas de enero 2026" }
    },
    tools: tools
);

if (result.ToolCalls.Count > 0)
{
    foreach (var tc in result.ToolCalls)
    {
        Console.WriteLine($"El modelo quiere llamar: {tc.FunctionName}");
        Console.WriteLine($"Con argumentos: {tc.FunctionArguments}");
        // Aquí EJECUTAS tu función real (ej. SP en BD) y devuelves el resultado
    }
}
```

**Definición de tool** (ya incluida en `FreeLlmApiExamples.ToolConsultarVentas`):

```csharp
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
```

---

## 5. Modelos probados

| Modelo | Tools | Estado | Uso recomendado |
|---|---|---|---|
| `deepseek-v4-flash` | ✅ | **Funciona** (rutea a `:fp8`) | Código, SQL, razonamiento |
| `deepseek-v4-flash-0731` | ✅ | Funciona | Alternativo DeepSeek |
| `gemini-3.8-flash` | ✅ | Funciona | General, multimodal |
| `gemini-3.7-flash` | ✅ | Funciona | Alternativo Gemini |
| `mistral-large-4` | ✅ | Funciona | Código, análisis |
| `mistral-code` | ✅ | Funciona | Especializado en código |
| `kilo-auto` | ✅ | Funciona (keyless) | Sin keys, respaldo |
| `deepseek-v3.1-fp4` | ❌ | Solo chat | Chat simple |
| `deepseek-v3.2-fp4` | ❌ | Solo chat | Chat simple |

> **Nota:** DeepSeek `v4-pro` y `v4-flash-thinking` requieren key extra (no available en tu FreeLLMAPI actual).

---

## 6. Inyección de dependencias (opcional)

En `Program.cs`:

```csharp
builder.Services.AddSingleton<FreeLlmApiClient>();
// o con configuración:
builder.Services.AddSingleton<FreeLlmApiClient>(sp => 
    new FreeLlmApiClient(
        baseUrl: "http://localhost:31415/v1",
        apiKey: "freellmapi-f6c8d881abe3e8538094d42f0fa7fb0214f88787f11b5a11"
    ));
```

Luego en tu servicio:

```csharp
public class MiServicio
{
    private readonly FreeLlmApiClient _llm;
    public MiServicio(FreeLlmApiClient llm) => _llm = llm;

    public async Task<string> GenerarReporteAsync(string prompt)
        => await _llm.ChatAsync("deepseek-v4-flash", prompt, "Eres analista de datos.");
}
```

---

## 7. Troubleshooting

| Error | Causa | Solución |
|---|---|---|
| `429 Too Many Requests` | Rate limit del proveedor (Inferbase, Google, etc.) | Esperar, usar otro modelo (`auto`, `kilo-auto`), o reducir frecuencia |
| `401 Unauthorized` | Key inválida o FreeLLMAPI no corriendo | Verifica dashboard `http://localhost:31415` → Keys → Test |
| `Model not found` | ID de modelo incorrecto | Usa `ListModelsAsync()` para ver IDs exactos |
| `HTTP 500 / timeout` | FreeLLMAPI caído o modelo no disponible | Reinicia app FreeLLMAPI, prueba `freellmapi/auto` |

---

## 8. Archivos en el repo

| Archivo | Descripción |
|---|---|
| `LavaFacil.Web/FreeLlmApiClient.cs` | Cliente principal (`ChatAsync`, `ChatWithToolsAsync`, `ListModelsAsync`) |
| `LavaFacil.Web/FreeLlmApiClient.Examples.cs` | Ejemplos copy-paste (`GenerarCodigoAsync`, `ToolConsultarVentas`, etc.) |
| `DOCS/CONEXION_POWERBI.md` | Guía Power BI/Excel para reportes (Proyecto 3) |

---

## 9. Test rápido (PowerShell)

```powershell
# Verifica que FreeLLMAPI responde
Invoke-RestMethod -Uri "http://localhost:31415/v1/models" `
  -Headers @{ Authorization = "Bearer freellmapi-f6c8d881abe3e8538094d42f0fa7fb0214f88787f11b5a11" }
```

---

**¿Dudas?** Abre el dashboard `http://localhost:31415` → Models / Keys / Logs para ver estado real de cada proveedor.