# frozen_string_literal: true

module Rack
  class Attack
    # 1. Safelist (Lista Branca)
    # Permite requisições locais sem limites
    safelist('allow from localhost') do |req|
      '127.0.0.1' == req.ip || '::1' == req.ip
    end

    # 2. Blocklist (Lista Negra)
    # Bloqueia varredores e bots procurando por vulnerabilidades comuns
    blocklist('block malicious scanners') do |req|
      # Bloqueia acessos a arquivos escondidos, PHP, ASP, etc.
      /\.(php|asp|env|git|sql|md)$/.match?(req.path) || req.path.include?('wp-admin')
    end

    # 3. Limite Global (Anti-DDoS e Spam)
    # Limita qualquer IP a 300 requisições a cada 5 minutos
    throttle('req/ip', limit: 300, period: 5.minutes) do |req|
      req.ip
    end

    # 4. Proteção contra Força Bruta no Sign In (Por IP)
    # Limita tentativas de login a 5 por minuto por IP
    throttle('signin/ip', limit: 5, period: 1.minute) do |req|
      if req.path == '/api/v1/auth/signin' && req.post?
        req.ip
      end
    end

    # 5. Proteção contra Força Bruta no Sign In (Por E-mail)
    # Protege contas específicas de serem atacadas por IPs distribuídos (botnets)
    throttle('signin/email', limit: 5, period: 1.minute) do |req|
      if req.path == '/api/v1/auth/signin' && req.post?
        req.params.dig('auth', 'email').to_s.downcase.presence
      end
    end

    # 6. Prevenção de Spam na Criação de Contas (Signup)
    # Evita que um mesmo IP crie várias contas em um curto período
    throttle('signup/ip', limit: 3, period: 1.hour) do |req|
      if req.path == '/api/v1/auth/signup' && req.post?
        req.ip
      end
    end

    # 7. Proteção no Reset de Senha (Evitar Spam de E-mails)
    throttle('password_reset/ip', limit: 2, period: 10.minutes) do |req|
      if req.path == '/api/v1/auth/password_reset_request' && req.post?
        req.ip
      end
    end

    # 8. Customização da Resposta de Bloqueio (JSON API)
    self.throttled_responder = lambda do |request|
      [
        429, # Status Too Many Requests
        { 'Content-Type' => 'application/json' },
        [{ error: "Muitas requisições. Por favor, aguarde um momento antes de tentar novamente." }.to_json]
      ]
    end

    # TODO: Testar esse throttle para verificar o funcionamento
    # 9. Limita downloads de ZIP a 10 por minuto por usuário autenticado
    throttle("zip_download/user", limit: 10, period: 1.minute) do |req|
      if req.path.include?("zip_download") && req.post?
        # Usa o token como identificador (evita colisões por IP compartilhado/VPN)
        req.env["HTTP_AUTHORIZATION"]
      end
    end
  end
end
