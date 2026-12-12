package com.dayboard.server;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

final class HoroscopeService {
  private static final Set<String> SIGNS = Set.of(
      "aries", "taurus", "gemini", "cancer", "leo", "virgo",
      "libra", "scorpio", "sagittarius", "capricorn", "aquarius", "pisces");

  record Result(
      String sign,
      String date,
      String period,
      String horoscope,
      boolean translated,
      String warning) {}

  private record FreeData(String sign, String date, String period, String horoscope) {}

  private record CacheEntry(Result result, Instant createdAt) {}

  private final String freeHoroscopeBase;
  private final String libreTranslateUrl;
  private final String libreTranslateApiKey;
  private final Duration cacheTtl;
  private final HttpClient http;
  private final Gson gson = new Gson();
  private final Map<String, CacheEntry> cache = new ConcurrentHashMap<>();

  HoroscopeService(
      String freeHoroscopeBase,
      String libreTranslateUrl,
      String libreTranslateApiKey,
      Duration cacheTtl) {
    this.freeHoroscopeBase = trimTrailingSlash(freeHoroscopeBase);
    this.libreTranslateUrl = trimTrailingSlash(libreTranslateUrl);
    this.libreTranslateApiKey = libreTranslateApiKey == null ? "" : libreTranslateApiKey.trim();
    this.cacheTtl = cacheTtl;
    this.http = HttpClient.newBuilder()
        .connectTimeout(Duration.ofSeconds(10))
        .build();
  }

  Result get(String rawSign, String rawLanguage) throws Exception {
    String sign = rawSign == null ? "" : rawSign.trim().toLowerCase();
    String language = rawLanguage == null || rawLanguage.isBlank()
        ? "en"
        : rawLanguage.trim().toLowerCase();
    if (!SIGNS.contains(sign)) {
      throw new IllegalArgumentException("invalid_sign");
    }
    if (!language.equals("en") && !language.equals("ru")) {
      throw new IllegalArgumentException("invalid_language");
    }

    String cacheKey = sign + "|" + language;
    CacheEntry cached = cache.get(cacheKey);
    String today = LocalDate.now().toString();
    if (cached != null
        && cached.createdAt().plus(cacheTtl).isAfter(Instant.now())
        && cached.result().date().equals(today)) {
      return cached.result();
    }

    FreeData free = fetchFree(sign);
    String text = free.horoscope();
    boolean translated = false;
    String warning = null;
    if (language.equals("ru")) {
      try {
        text = translateToRussian(text);
        translated = true;
      } catch (Exception error) {
        warning = "translation_unavailable";
      }
    }

    Result result = new Result(
        free.sign(),
        free.date(),
        free.period(),
        text,
        translated,
        warning);
    if (translated || language.equals("en")) {
      cache.put(cacheKey, new CacheEntry(result, Instant.now()));
    }
    return result;
  }

  private FreeData fetchFree(String sign) throws Exception {
    String url = freeHoroscopeBase
        + "/api/v1/get-horoscope/daily?sign="
        + URLEncoder.encode(sign, StandardCharsets.UTF_8);
    HttpRequest request = HttpRequest.newBuilder(URI.create(url))
        .timeout(Duration.ofSeconds(12))
        .header("Accept", "application/json")
        .GET()
        .build();
    HttpResponse<String> response = http.send(
        request, HttpResponse.BodyHandlers.ofString());
    if (response.statusCode() != 200) {
      throw new UpstreamException("free_horoscope_status_" + response.statusCode());
    }
    JsonObject root = gson.fromJson(response.body(), JsonObject.class);
    if (root == null || !root.has("data") || !root.get("data").isJsonObject()) {
      throw new UpstreamException("free_horoscope_invalid_json");
    }
    JsonObject data = root.getAsJsonObject("data");
    String horoscope = stringField(data, "horoscope");
    String date = stringField(data, "date");
    String period = stringField(data, "period");
    String returnedSign = stringField(data, "sign");
    if (horoscope.isBlank() || date.isBlank()) {
      throw new UpstreamException("free_horoscope_empty");
    }
    return new FreeData(
        returnedSign.isBlank() ? sign : returnedSign.toLowerCase(),
        date,
        period.isBlank() ? "daily" : period,
        horoscope);
  }

  private String translateToRussian(String text) throws Exception {
    JsonObject body = new JsonObject();
    body.addProperty("q", text);
    body.addProperty("source", "en");
    body.addProperty("target", "ru");
    body.addProperty("format", "text");
    if (!libreTranslateApiKey.isBlank()) {
      body.addProperty("api_key", libreTranslateApiKey);
    }

    HttpRequest request = HttpRequest.newBuilder(
            URI.create(libreTranslateUrl + "/translate"))
        .timeout(Duration.ofSeconds(20))
        .header("Content-Type", "application/json")
        .header("Accept", "application/json")
        .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(body)))
        .build();
    HttpResponse<String> response = http.send(
        request, HttpResponse.BodyHandlers.ofString());
    if (response.statusCode() != 200) {
      throw new UpstreamException("libretranslate_status_" + response.statusCode());
    }
    JsonObject root = gson.fromJson(response.body(), JsonObject.class);
    String translated = root == null ? "" : stringField(root, "translatedText");
    if (translated.isBlank()) {
      throw new UpstreamException("libretranslate_empty");
    }
    return translated;
  }

  private static String stringField(JsonObject object, String name) {
    if (!object.has(name) || object.get(name).isJsonNull()) {
      return "";
    }
    return object.get(name).getAsString();
  }

  private static String trimTrailingSlash(String value) {
    if (value.endsWith("/")) {
      return value.substring(0, value.length() - 1);
    }
    return value;
  }

  static final class UpstreamException extends Exception {
    UpstreamException(String message) {
      super(message);
    }
  }
}
