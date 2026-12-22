# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

basil = Pet.find_or_create_by!(name: "Basil")
finch = Pet.find_or_create_by!(name: "Finch")

finch.dosings.create! if finch.dosings.created_today.none?

basil.dosings.create!(side: :left, created_at: 1.day.ago) if basil.dosings.none?
