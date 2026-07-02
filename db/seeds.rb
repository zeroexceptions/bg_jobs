# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# db/seeds.rb

puts "🌱 Seeding users..."

users = [
  { name: 'Alice Johnson', username: 'alice', email: 'alice@example.com' },
  { name: 'Bob Smith',     username: 'bob',   email: 'bob@example.com' },
  { name: 'Carol Davis',   username: 'carol', email: 'carol@example.com' }
]

users.each do |attrs|
  begin
    user = User.find_or_create_by!(email: attrs[:email]) do |u|
      u.name = attrs[:name]
      u.username = attrs[:username]
    end
    puts "✅ User '#{user.username}' (#{user.email}) created or already exists."
  rescue ActiveRecord::RecordInvalid => e
    puts "⚠️  Could not create user #{attrs[:username]}: #{e.message}"
  end
end

puts "✅ Done seeding #{User.count} users!"
