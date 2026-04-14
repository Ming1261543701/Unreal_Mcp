# C++ Unregistered Handlers

**Generated:** 2026-04-14
**Status:** Documentation Only - No Fix Applied

## Summary

The following C++ handler implementations exist in `plugins/McpAutomationBridge/Source/McpAutomationBridge/Private/` but are **not registered** in `UMcpAutomationBridgeSubsystem::InitializeHandlers()` (located in `McpAutomationBridgeSubsystem.cpp`). This means the TypeScript MCP server sends requests that the C++ Bridge cannot dispatch, resulting in timeout or error responses.

## Unregistered Handlers

### 1. `manage_logs`

| Field | Value |
|---|---|
| **C++ File** | `McpAutomationBridge_LogHandlers.cpp` |
| **Handler Method** | `HandleLogAction()` |
| **TS Routing** | `consolidated-tool-handlers.ts` line 300: `system_control` action `subscribe`/`unsubscribe` → `executeAutomationRequest(tools, 'manage_logs', ...)` |
| **SubActions** | `subscribe` (enable log streaming), `unsubscribe` (disable log streaming) |
| **Impact** | Log streaming subscribe/unsubscribe via `system_control` tool will fail - requests reach C++ but no handler matches `manage_logs` |

**Required Registration:**
```cpp
RegisterHandler(TEXT("manage_logs"),
    [this](const FString &R, const FString &A,
           const TSharedPtr<FJsonObject> &P,
           TSharedPtr<FMcpBridgeWebSocket> S) {
        return HandleLogAction(R, A, P, S);
    });
```

---

### 2. `manage_debug`

| Field | Value |
|---|---|
| **C++ File** | `McpAutomationBridge_DebugHandlers.cpp` |
| **Handler Method** | `HandleDebugAction()` |
| **TS Routing** | `consolidated-tool-handlers.ts` line 301: `system_control` action `spawn_category` → `executeAutomationRequest(tools, 'manage_debug', ...)` |
| **SubActions** | `spawn_category` (toggle gameplay debugger category visibility) |
| **Impact** | Gameplay debugger category toggling via `system_control` tool will fail - requests reach C++ but no handler matches `manage_debug` |

**Required Registration:**
```cpp
RegisterHandler(TEXT("manage_debug"),
    [this](const FString &R, const FString &A,
           const TSharedPtr<FJsonObject> &P,
           TSharedPtr<FMcpBridgeWebSocket> S) {
        return HandleDebugAction(R, A, P, S);
    });
```

---

### 3. `manage_insights`

| Field | Value |
|---|---|
| **C++ File** | `McpAutomationBridge_InsightsHandlers.cpp` |
| **Handler Method** | `HandleInsightsAction()` |
| **TS Routing** | `consolidated-tool-handlers.ts` line 302: `system_control` action `start_session` → `executeAutomationRequest(tools, 'manage_insights', ...)` |
| **SubActions** | `start_session` (start Unreal Insights trace session with optional channels) |
| **Impact** | Unreal Insights trace session start via `system_control` tool will fail - requests reach C++ but no handler matches `manage_insights` |

**Required Registration:**
```cpp
RegisterHandler(TEXT("manage_insights"),
    [this](const FString &R, const FString &A,
           const TSharedPtr<FJsonObject> &P,
           TSharedPtr<FMcpBridgeWebSocket> S) {
        return HandleInsightsAction(R, A, P, S);
    });
```

## Fix Location

All three `RegisterHandler()` calls need to be added to:

```
plugins/McpAutomationBridge/Source/McpAutomationBridge/Private/McpAutomationBridgeSubsystem.cpp
```

Inside the method `UMcpAutomationBridgeSubsystem::InitializeHandlers()` (currently spanning lines 479-1285).

## Verification

After adding registrations, verify:
1. The handler method declarations exist in `McpAutomationBridgeSubsystem.h`
2. The C++ plugin compiles without errors
3. Integration test: `system_control` with `subscribe`/`unsubscribe`/`spawn_category`/`start_session` actions return success
