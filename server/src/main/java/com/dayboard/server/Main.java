package com.dayboard.server;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.net.http.HttpTimeoutException;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.Executors;

public final class Main {
  private static final Gson GSON = new Gson();

  private Main() {}

  public static void main(String[] args) throws Exception {
    int port = intEnv("PORT", 8082);
    String freeBase = env(
        "FREE_HOROSCOPE_BASE", "https://freehoroscopeapi.com");
    String libreUrl = env(
        "LIBRETRANSLATE_URL", "http://localhost:5001");
    String libreKey = env("LIBRETRANSLATE_API_KEY", "");
    Duration ttl = Duration.ofSeconds(intEnv("CACHE_TTL_SECONDS", 21600));

    HoroscopeService service = new HoroscopeService(
        freeBase, libreUrl, libreKey, ttl);

    HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
    server.createContext("/health", exchange -> {
      if (handleOptions(exchange)) {
        return;
      }
      JsonObject body = new JsonObject();
      body.addProperty("status", "ok");
      sendJson(exchange, 200, body);
    });
    server.createContext("/api/horoscope", exchange -> {
      if (handleOptions(exchange)) {
        return;
      }
      if (!"GET".equalsIgnoreCase(exchange.getRequestMethod())) {
        sendError(exchange, 405, "method_not_allowed");
        return;
      }
      Map<String, String> query = parseQuery(exchange.getRequestURI().getRawQuery());
      try {
        HoroscopeService.Result result = service.get(
            query.get("sign"), query.getOrDefault("lang", "en"));
        JsonObject body = new JsonObject();
        body.addProperty("sign", result.sign());
        body.addProperty("date", result.date());
        body.addProperty("period", result.period());
        body.addProperty("horoscope", result.horoscope());
        body.addProperty("sourceLanguage", "en");
        body.addProperty("translated", result.translated());
        if (result.warning() != null) {
          body.addProperty("warning", result.warning());
        }
        JsonObject attribution = new JsonObject();
        attribution.addProperty("text", "Powered by FreeHoroscopeAPI");
        attribution.addProperty("url", "https://freehoroscopeapi.com/");
        body.add("attribution", attribution);
        sendJson(exchange, 200, body);
      } catch (IllegalArgumentException error) {
        sendError(exchange, 400, error.getMessage());
      } catch (HttpTimeoutException error) {
        sendError(exchange, 504, "upstream_timeout");
      } catch (HoroscopeService.UpstreamException error) {
        sendError(exchange, 502, "upstream_unavailable");
      } catch (Exception error) {
        error.printStackTrace(System.err);
        sendError(exchange, 502, "upstream_unavailable");
      }
    });

    server.setExecutor(Executors.newFixedThreadPool(4));
    server.start();
    System.out.println("Day Board horoscope backend listening on http://localhost:" + port);
    System.out.println("FreeHoroscopeAPI: " + freeBase);
    System.out.println("LibreTranslate: " + libreUrl);
  }

  private static boolean handleOptions(HttpExchange exchange) throws IOException {
    addCors(exchange);
    if ("OPTIONS".equalsIgnoreCase(exchange.getRequestMethod())) {
      exchange.sendResponseHeaders(204, -1);
      exchange.close();
      return true;
    }
    return false;
  }

  private static void sendJson(HttpExchange exchange, int status, JsonObject body)
      throws IOException {
    addCors(exchange);
    byte[] bytes = GSON.toJson(body).getBytes(StandardCharsets.UTF_8);
    exchange.getResponseHeaders().set(
        "Content-Type", "application/json; charset=utf-8");
    exchange.sendResponseHeaders(status, bytes.length);
    try (OutputStream output = exchange.getResponseBody()) {
      output.write(bytes);
    }
  }

  private static void sendError(HttpExchange exchange, int status, String code)
      throws IOException {
    JsonObject body = new JsonObject();
    body.addProperty("error", code);
    body.addProperty("code", code);
    sendJson(exchange, status, body);
  }

  private static void addCors(HttpExchange exchange) {
    exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
    exchange.getResponseHeaders().set("Access-Control-Allow-Methods", "GET, OPTIONS");
    exchange.getResponseHeaders().set(
        "Access-Control-Allow-Headers", "Content-Type");
  }

  private static Map<String, String> parseQuery(String rawQuery) {
    Map<String, String> values = new HashMap<>();
    if (rawQuery == null || rawQuery.isBlank()) {
      return values;
    }
    for (String pair : rawQuery.split("&")) {
      String[] parts = pair.split("=", 2);
      String key = URLDecoder.decode(parts[0], StandardCharsets.UTF_8);
      String value = parts.length > 1
          ? URLDecoder.decode(parts[1], StandardCharsets.UTF_8)
          : "";
      values.put(key, value);
    }
    return values;
  }

  private static String env(String name, String fallback) {
    String value = System.getenv(name);
    return value == null || value.isBlank() ? fallback : value;
  }

  private static int intEnv(String name, int fallback) {
    try {
      return Integer.parseInt(env(name, Integer.toString(fallback)));
    } catch (NumberFormatException error) {
      return fallback;
    }
  }
}
