import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

class RegisterLoadTest extends Simulation {

  val httpProtocol = http
    .baseUrl("http://localhost:4000")
    .acceptHeader("application/json")
    .contentTypeHeader("application/json")
    .userAgentHeader("Gatling Load Test")

  // Feeder para gerar 10.000 usuários únicos
  val userFeeder = Iterator.from(1).map(i => Map(
    "username" -> s"user$i",
    "password" -> "securepassword123"
  ))

  val registerScenario = scenario("Register 10000 Users Simultaneously")
    .feed(userFeeder)
    .exec(
      http("POST /api/register")
        .post("/api/register")
        .body(StringBody("""{"username": "${username}", "password": "${password}"}"""))
        .asJson
        .check(status.in(200, 201))
        .check(jsonPath("$.message").exists)
    )

  setUp(
    registerScenario.inject(
      // Injeta 10.000 usuários ao longo de 30 segundos
      rampUsers(10000) during (30 seconds)
    )
  ).protocols(httpProtocol)
    .assertions(
      // Validações de performance
      global.responseTime.max.lt(15000),      // Tempo máximo: 15 segundos
      global.responseTime.mean.lt(3000),      // Tempo médio: 3 segundos
      global.responseTime.percentile3.lt(8000), // 95º percentil: 8 segundos
      global.successfulRequests.percent.gt(85), // Taxa de sucesso: > 85%
      global.failedRequests.count.lt(1500)     // Máximo 1500 falhas
    )
}
