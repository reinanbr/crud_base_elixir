import io.gatling.core.Predef._
import io.gatling.http.Predef._
import scala.concurrent.duration._

class CrudBaseLoadTest extends Simulation {

  val httpProtocol = http
    .baseUrl("http://localhost:4000")
    .acceptHeader("application/json")
    .contentTypeHeader("application/json")

  // Cenário de teste para o endpoint /register
  val registerScenario = scenario("Register Users Load Test")
    .exec { session =>
      // Gera um número único para cada usuário
      val userId = session("userId").as[Int]
      session.set("username", s"user$userId")
        .set("password", "password123")
    }
    .exec(
      http("Register User")
        .post("/api/register")
        .body(StringBody("""{"username": "${username}", "password": "${password}"}"""))
        .check(status.in(200, 201))
        .check(jsonPath("$.message").exists)
    )

  // Configuração de injeção de usuários
  setUp(
    registerScenario.inject(
      // Injeta 10.000 usuários ao longo de 30 segundos (aproximadamente 333 usuários por segundo)
      rampUsers(10000) during (30 seconds)
    ).protocols(httpProtocol)
  ).assertions(
    // Assertions para validar a performance
    global.responseTime.max.lt(5000), // Tempo de resposta máximo deve ser menor que 5 segundos
    global.responseTime.mean.lt(1000), // Tempo de resposta médio deve ser menor que 1 segundo
    global.successfulRequests.percent.gt(95) // Taxa de sucesso deve ser maior que 95%
  ).protocols(httpProtocol)
}

// Classe para gerar dados únicos para cada usuário
class RegisterUserSimulation extends Simulation {

  val httpProtocol = http
    .baseUrl("http://localhost:4000")
    .acceptHeader("application/json")
    .contentTypeHeader("application/json")

  // Feeder para gerar dados únicos
  val userFeeder = Iterator.from(1).map(i => Map("userId" -> i, "username" -> s"user$i", "password" -> "password123"))

  val registerScenario = scenario("Register 10000 Users")
    .feed(userFeeder)
    .exec(
      http("Register User")
        .post("/api/register")
        .body(StringBody("""{"username": "${username}", "password": "${password}"}"""))
        .check(status.in(200, 201))
        .check(jsonPath("$.message").exists)
        .check(jsonPath("$.user.username").is("${username}"))
    )

  setUp(
    registerScenario.inject(
      // Estratégia de injeção: 10.000 usuários em 30 segundos
      rampUsers(10000) during (30 seconds)
    )
  ).protocols(httpProtocol)
    .assertions(
      global.responseTime.max.lt(10000), // Máximo 10 segundos por requisição
      global.responseTime.mean.lt(2000), // Média de 2 segundos
      global.responseTime.percentile3.lt(5000), // 95% das requisições em menos de 5 segundos
      global.successfulRequests.percent.gt(90), // Taxa de sucesso maior que 90%
      global.failedRequests.count.lt(1000) // Menos de 1000 falhas
    )
}
