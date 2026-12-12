package com.dayboard.server;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.google.gson.JsonObject;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.LocalDate;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class HoroscopeServiceTest {
  private HttpServer freeServer;
  private HttpServer libreServer;
  private final AtomicInteger freeCalls = new AtomicInteger();
  private final AtomicInteger libreCalls = new AtomicInteger();
  private volatile int libreStatus = 200;

  @BeforeEach
  void startStubs() throws IOException {
    freeServer = HttpServer.create(new InetSocketAddress(0), 0);
    freeServer.createContext("/api/v1/get-horoscope/daily", exchange -> {
      freeCalls.incrementAndGet();
      String date = LocalDate.now().toString();
      String json = "{\"data\":{\"date\":\"" + date
          + "\",\"period\":\"daily\",\"sign\":\"Leo\","
          + "\"horoscope\":\"A calm day for growth.\"}}";
      respond(exchange, 200, json);
    });
    freeServer.start();

    libreServer = HttpServer.create(new InetSocketAddress(0), 0);
    libreServer.createContext("/translate", exchange -> {
      libreCalls.incrementAndGet();
      if (libreStatus != 200) {
        respond(exchange, libreStatus, "{\"error\":\"down\"}");
        return;
      }
      respond(exchange, 200, "{\"translatedText\":\"Спокойный день для роста.\"}");
    });
    libreServer.start();
  }

  @AfterEach
  void stopStubs() {
    freeServer.stop(0);
    libreServer.stop(0);
  }

  @Test
  void returnsEnglishTextWithoutTranslation() throws Exception {
    HoroscopeService service = service();

    HoroscopeService.Result result = service.get("leo", "en");

    assertEquals("leo", result.sign());
    assertEquals("daily", result.period());
    assertEquals("A calm day for growth.", result.horoscope());
    assertFalse(result.translated());
    assertEquals(1, freeCalls.get());
    assertEquals(0, libreCalls.get());
  }

  @Test
  void translatesToRussian() throws Exception {
    HoroscopeService service = service();

    HoroscopeService.Result result = service.get("leo", "ru");

    assertEquals("Спокойный день для роста.", result.horoscope());
    assertTrue(result.translated());
    assertEquals(1, libreCalls.get());
  }

  @Test
  void fallsBackToEnglishWhenTranslationFails() throws Exception {
    libreStatus = 503;
    HoroscopeService service = service();

    HoroscopeService.Result result = service.get("leo", "ru");

    assertEquals("A calm day for growth.", result.horoscope());
    assertFalse(result.translated());
    assertEquals("translation_unavailable", result.warning());
  }

  @Test
  void retriesTranslationAfterAFallback() throws Exception {
    libreStatus = 503;
    HoroscopeService service = service();

    service.get("leo", "ru");
    libreStatus = 200;
    HoroscopeService.Result result = service.get("leo", "ru");

    assertTrue(result.translated());
    assertEquals(2, libreCalls.get());
  }

  @Test
  void cachesBySignAndLanguage() throws Exception {
    HoroscopeService service = service();

    service.get("leo", "ru");
    service.get("leo", "ru");

    assertEquals(1, freeCalls.get());
    assertEquals(1, libreCalls.get());
  }

  @Test
  void rejectsInvalidInput() {
    HoroscopeService service = service();

    assertThrows(IllegalArgumentException.class, () -> service.get("unknown", "en"));
    assertThrows(IllegalArgumentException.class, () -> service.get("leo", "de"));
  }

  private HoroscopeService service() {
    return new HoroscopeService(
        "http://localhost:" + freeServer.getAddress().getPort(),
        "http://localhost:" + libreServer.getAddress().getPort(),
        "",
        Duration.ofHours(1));
  }

  private static void respond(
      com.sun.net.httpserver.HttpExchange exchange,
      int status,
      String body) throws IOException {
    byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
    exchange.getResponseHeaders().set("Content-Type", "application/json");
    exchange.sendResponseHeaders(status, bytes.length);
    try (OutputStream output = exchange.getResponseBody()) {
      output.write(bytes);
    }
  }

  @Test
  void resultIsNeverNull() throws Exception {
    assertNotNull(service().get("leo", "en"));
  }
}
