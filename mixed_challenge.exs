defmodule MixedChallenge do
  # Simula resposta de um serviço Java externo
  defp mock_java_call(_data) do
    # No teste real: HTTPoison.post("http://java:8080/api/process", Jason.encode!(data))
    # Aqui simulamos sucesso ou erro aleatório:
    if :rand.uniform(10) > 2,
      do: {:ok, %{processed: true, timestamp: System.system_time(:second)}},
      else: {:error, "Java service unavailable"}
  end

  def process_and_send(items) do
    processed =
      items
      |> Enum.filter(fn %{priority: p} -> p == "high" end)
      |> Enum.map(fn item -> %{item | value: item.value * 1.1} end)

    case mock_java_call(processed) do
      {:ok, response} ->
        %{status: "sent", count: length(processed), java_response: response}

      {:error, reason} ->
        %{status: "failed", reason: reason}
    end
  end
end

# --- TESTE AUTOMÁTICO (NÃO MEXA) ---
items = [
  %{id: 1, value: 100.0, priority: "high"},
  %{id: 2, value: 50.0, priority: "low"},
  %{id: 3, value: 200.0, priority: "high"},
  %{id: 4, value: 75.0, priority: "medium"}
]

result = MixedChallenge.process_and_send(items)
IO.inspect(result, label: "Resultado")

# Validação básica (a banca testa assim):
case result do
  %{status: "sent", count: 2} -> IO.puts("✅ PASSOU - Lógica correta")
  %{status: "failed"} -> IO.puts("⚠️  Java simulado fora do ar (tente rodar de novo)")
  _ -> IO.puts("❌ FALHOU - Estrutura de retorno incorreta")
end
