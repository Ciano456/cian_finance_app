# Force .env to override any pre-set ENV vars (e.g., empty ADMIN_HASH from shell)
if defined?(Dotenv)
  Dotenv.overload(Rails.root.join('.env'))
  Rails.logger.info "Dotenv OVERLOAD from #{Rails.root.join('.env')}"
end
