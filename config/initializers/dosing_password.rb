# Shared password for logging doses and signing up for notifications.
# Development and test have a default; production stays locked if DOSING_PASSWORD is unset.
Rails.application.config.x.dosing_password = ENV["DOSING_PASSWORD"].presence || ("basil" if Rails.env.local?)
