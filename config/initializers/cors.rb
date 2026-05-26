# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  # Localhost (browser dev / Docker)
  allow do
    origins "http://localhost:8080",
            "http://127.0.0.1:8080",
            "https://homeserver.tailf35e8e.ts.net:9000"

    resource "*",
             headers: :any,
             methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
             credentials: true
  end

  # Local network – mobile devices on the same Wi-Fi (192.168.x.x / 10.x.x.x / 172.16-31.x.x)
  allow do
    origins(/\Ahttp:\/\/(192\.168\.\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})(:\d+)?\z/)

    resource "*",
             headers: :any,
             methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
             credentials: true
  end

  # Zrok / Ngrok tunnels for remote testing
  allow do
    origins(/\Ahttps:\/\/.*\.zrok\.io\z/, /\Ahttps:\/\/.*\.ngrok-free\.app\z/)

    resource "*",
             headers: :any,
             methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
             credentials: true
  end

  # Produção
  if ENV["FRONTEND_URL"].present?
    allow do
      origins ENV["FRONTEND_URL"]
      resource "*",
               headers: :any,
               methods: [ :get, :post, :put, :patch, :delete, :options, :head ],
               credentials: true
    end
  end
end
