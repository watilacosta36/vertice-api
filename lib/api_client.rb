# frozen_string_literal: true

class ApiClient
  def initialize(path: nil)
    @base_url =  "https://api-sandbox.asaas.com/v3"
    @api_key = Rails.application.credentials.dig(:asaas, :api_key)
  end

  def get(path, params = {})
    request(:get, path, params)
  end

  def post(path, body = {})
    request(:post, path, body)
  end

  private

  def request(http_method, path, payload)
    connection.public_send(http_method, path, payload)
  end

  def connection
    @connection ||= Faraday.new(
      url: @base_url,
      headers: default_headers
    ) do |f|
      f.request :json
      f.response :json, content_type: /\bjson$/
      f.adapter Faraday.default_adapter
    end
  end

  def default_headers
    {
      "accept": "application/json",
      "User-Agent": "Acervoimob",
      "content-type": "application/json",
      "access_token": @api_key
    }
  end
end
