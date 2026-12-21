Rails.application.config.x.google_routes_api_url =
  ENV.fetch(
    "GOOGLE_ROUTES_API_URL",
    "https://routes.googleapis.com/directions/v2:computeRoutes"
  )
