module Blacklight::Oembed
  class EmbedController < ActionController::Base

    def show
      render json: { html: get_embed_content(params[:url], additional_params) }
    end

    private

    def get_embed_content(url, add_params = {})
      begin
        OEmbed::Providers.get(url, add_params.transform_values { |v| CGI.escape(v) }).html.html_safe
      # OEmbed::Error covers NotFound (404) as well as UnknownResponse, raised for
      # other error statuses (e.g. a provider refusing to embed a resource with a 400)
      # and for network or parsing failures.
      rescue OEmbed::Error => e
        logger.warn("Unable to fetch oEmbed content for #{url}: #{e.class} #{e.message}")
        response.status = 400
        ""
      end
    end

    ##
    # Allows for blacklight-oembed users to pass through additional configured
    # parameters
    def additional_params
      params
        .slice(*Blacklight::Oembed::Engine.config.additional_params)
        .to_unsafe_h
        .symbolize_keys
    end
  end
end
