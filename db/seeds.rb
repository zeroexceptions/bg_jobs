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
  { name: 'user1', username: 'user1', email: 's1287nkibr@mkzaso.com' },
  { name: 'user2', username: 'user2', email: 'vibem19355@dropeso.com' },
  { name: 'user3', username: 'user3', email: 'otter47197@aminating.com' },
  { name: 'user4', username: 'user4', email: 'iyyus@2200freefonts.com' }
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

puts "✅ Done seeding users!"
