# Ruby Arrays & Hashes — a JS-to-Ruby crash course
#
# Run this whole file with:
#   ruby RUBY_ARRAYS_HASHES_GUIDE.rb
#
# Or open `irb` (Ruby's REPL, like the browser console) and paste sections in one at a time.

puts "=" * 60
puts "ARRAYS"
puts "=" * 60

# Creating an array
fruits = ["apple", "banana", "cherry"]
# JS: const fruits = ["apple", "banana", "cherry"]

puts fruits.inspect            # ["apple", "banana", "cherry"]  (inspect = like console.log for data)
puts fruits[0]                 # "apple"   — same indexing as JS
puts fruits[-1]                # "cherry"  — negative index = from the end (no JS equivalent, JS needs .at(-1))
puts fruits.length             # 3         — JS: fruits.length
puts fruits.size               # 3         — alias for .length

puts "-" * 40
puts "Adding & removing items (push/pop/shift/unshift work exactly like JS!)"
puts "-" * 40

fruits.push("date")            # JS: fruits.push("date")
fruits << "elderberry"         # Ruby-only shorthand for push, very common
puts fruits.inspect            # ["apple", "banana", "cherry", "date", "elderberry"]

last = fruits.pop               # JS: fruits.pop()  — removes & returns last item
puts "popped: #{last}"          # popped: elderberry

first = fruits.shift            # JS: fruits.shift() — removes & returns first item
puts "shifted: #{first}"        # shifted: apple

fruits.unshift("apricot")       # JS: fruits.unshift("apricot") — adds to front
puts fruits.inspect             # ["apricot", "banana", "cherry", "date"]

puts "-" * 40
puts "Other common array methods"
puts "-" * 40

nums = [5, 3, 9, 1, 3, 7,2]

# nums.each do |num|
#   puts "number: #{num}"
# end

evens = nums.select { |num| num.even?}
odds = nums.reject { |num| num.even?}
puts evens.inspect
puts nums.inspect
puts odds.inspect


nums.each do  |key,value|
  puts key,value
end

puts nums.include?(9)           # true   — JS: nums.includes(9)
puts nums.first                 # 5      — JS: nums[0] or nums.at(0)
puts nums.last                  # 7      — JS: nums[nums.length - 1] or nums.at(-1)
puts nums.sort.inspect          # [1, 3, 3, 5, 7, 9]  — JS: [...nums].sort((a,b) => a-b)
puts nums.reverse.inspect       # [7, 3, 1, 9, 3, 5]  — JS: [...nums].reverse()
puts nums.uniq.inspect          # [5, 3, 9, 1, 7]     — JS: [...new Set(nums)]
puts nums.sum                   # 28     — JS: nums.reduce((a,b) => a+b, 0)
puts nums.min                   # 1      — JS: Math.min(...nums)
puts nums.max                   # 9      — JS: Math.max(...nums)
puts nums.flatten.inspect       # flattens nested arrays — JS: nums.flat()
puts nums.compact.inspect       # removes nils          — JS has no direct equivalent (filter(x => x != null))
puts nums.join(", ")            # "5, 3, 9, 1, 3, 7"    — JS: nums.join(", ")

puts "=" * 60
puts "ITERATING OVER ARRAYS"
puts "=" * 60

# .each  — like JS forEach, just loops, returns the original array
nums.each do |n|
  puts "each: #{n}"
end
# JS: nums.forEach(n => console.log(n))

# .each_with_index — like JS forEach(item, index)
fruits.each_with_index do |fruit, i|
  puts "#{i}: #{fruit}"
end
# JS: fruits.forEach((fruit, i) => console.log(`${i}: ${fruit}`))

# .map — transforms each item into a NEW array (does not mutate original)
doubled = nums.map { |n| n * 2 }
puts doubled.inspect             # [10, 6, 18, 2, 6, 14]
# JS: const doubled = nums.map(n => n * 2)

# .select (alias: .filter) — keep items that match a condition
evens = nums.select { |n| n.even? }
puts evens.inspect                # [] (nums has no even numbers in this example)
# JS: const evens = nums.filter(n => n % 2 === 0)

# .reject — opposite of select, keep items that DON'T match
odds = nums.reject { |n| n.even? }
puts odds.inspect
# JS: const odds = nums.filter(n => n % 2 !== 0)

# .reduce (alias: .inject) — accumulate into a single value
total = nums.reduce(0) { |sum, n| sum + n }
puts total                        # 28
# JS: const total = nums.reduce((sum, n) => sum + n, 0)

# .find (alias: .detect) — first item matching a condition
found = nums.find { |n| n > 5 }
puts found                        # 9
# JS: const found = nums.find(n => n > 5)

# for loop — exists but rarely used in idiomatic Ruby, .each is preferred
for fruit in fruits
  puts "for-loop: #{fruit}"
end

puts "=" * 60
puts "HASHES (Ruby's version of a JS object / Map)"
puts "=" * 60

# Creating a hash
person = { name: "Alice", age: 30, city: "Berlin" }
# JS: const person = { name: "Alice", age: 30, city: "Berlin" }
# Note: `name: "Alice"` is shorthand for `:name => "Alice"` (symbol keys)

puts person.inspect
puts person[:name]                # "Alice"   — JS: person.name  or person["name"]
puts person.fetch(:age)           # 30        — like JS but raises if key is missing (safer)
puts person.fetch(:country, "unknown")  # "unknown" — fetch with a default value

puts "-" * 40
puts "Hash syntax through Ruby's history: symbols vs strings vs JS-style"
puts "-" * 40

# 1) HASH ROCKET (=>) — exists since Ruby 1.0 (the original, always works).
#    Works with ANY object as the key: symbols, strings, numbers, etc.
old_symbol_keys = { :name => "Alice", :age => 30 }
old_string_keys = { "name" => "Alice", "age" => 30 }
puts old_symbol_keys.inspect     # {:name=>"Alice", :age=>30}
puts old_string_keys.inspect     # {"name"=>"Alice", "age"=>30}
# JS has no equivalent split — plain objects only use string/symbol-like keys via {}

# 2) JSON/JS-STYLE SHORTHAND for symbol keys — added in Ruby 1.9 (2009).
#    `name: "Alice"` is just sugar for `:name => "Alice"`. Looks like a JS object
#    literal, but the key is STILL a symbol (:name), not a string ("name").
new_symbol_keys = { name: "Alice", age: 30 }
puts new_symbol_keys.inspect       # {:name=>"Alice", :age=>30}
puts new_symbol_keys.class         # Hash
puts new_symbol_keys.keys.first.class  # Symbol (not String!)

# Gotcha: quoting the key before the colon (Ruby 2.2+, for keys that aren't
# valid identifiers, e.g. dashes) STILL produces a symbol, not a string:
weird_key_hash = { "foo-bar": 1 }
puts weird_key_hash.inspect          # {:"foo-bar"=>1}
puts weird_key_hash.keys.first.class # Symbol

# If you actually want STRING keys (e.g. matching JSON from an API), you must
# use the hash rocket or JSON.parse — there's no JS-object-literal shorthand for them:
api_style = { "name" => "Alice", "age" => 30 }  # e.g. what JSON.parse(json_str) gives you
puts api_style.inspect               # {"name"=>"Alice", "age"=>30}

# 3) SHORTHAND for local variables/methods as keys — added in Ruby 3.1 (2021).
#    Just like JS's `{x, y}` shorthand for `{x: x, y: y}`.
name = "Bob"
age = 25
shorthand = { name:, age: }          # equivalent to { name: name, age: age }
puts shorthand.inspect               # {:name=>"Bob", :age=>25}
# JS: const shorthand = { name, age }

# Why symbols are the Ruby convention for hash keys (unlike JS, which just uses strings):
# symbols are immutable and reused in memory (faster comparisons, less memory),
# so they're preferred for internal/fixed keys. Use strings when keys come from
# external/dynamic data (JSON, user input, DB column names as strings, etc.)

puts "-" * 40
puts "Adding, updating, removing keys"
puts "-" * 40

person[:email] = "alice@example.com"   # JS: person.email = "alice@example.com"
puts person.inspect

person[:age] = 31                      # update existing key, same syntax as JS
puts person[:age]

person.delete(:city)                   # JS: delete person.city
puts person.inspect

puts "-" * 40
puts "Other common hash methods"
puts "-" * 40

puts person.key?(:name)          # true  — JS: "name" in person  or person.hasOwnProperty("name")
puts person.has_key?(:name)      # same as key?, more readable
puts person.value?("Alice")      # true  — JS: Object.values(person).includes("Alice")
puts person.keys.inspect         # [:name, :age, :email]     — JS: Object.keys(person)
puts person.values.inspect       # ["Alice", 31, "alice@example.com"] — JS: Object.values(person)
puts person.length               # 3     — JS: Object.keys(person).length
puts person.empty?               # false — JS: Object.keys(person).length === 0

merged = person.merge(city: "Munich")   # returns a NEW hash — JS: { ...person, city: "Munich" }
puts merged.inspect

puts "=" * 60
puts "ITERATING OVER HASHES"
puts "=" * 60

# .each — gives you |key, value| pairs
person.each do |key, value|
  puts "#{key} => #{value}"
end
# JS: Object.entries(person).forEach(([key, value]) => console.log(`${key} => ${value}`))

# .each_key / .each_value — iterate just keys or just values
person.each_key { |k| puts "key: #{k}" }
person.each_value { |v| puts "value: #{v}" }

# .map on a hash — returns an ARRAY (not a hash!) unless you convert it back
upcased_pairs = person.map { |k, v| "#{k.upcase}: #{v}" }
puts upcased_pairs.inspect
# JS: Object.entries(person).map(([k, v]) => `${k.toUpperCase()}: ${v}`)

# .select on a hash — filters to a new hash
strings_only = person.select { |k, v| v.is_a?(String) }
puts strings_only.inspect
# JS: Object.fromEntries(Object.entries(person).filter(([k, v]) => typeof v === "string"))

# .transform_values — like .map but keeps it a hash, only touches values
shouted = person.transform_values { |v| v.to_s.upcase }
puts shouted.inspect
# JS: Object.fromEntries(Object.entries(person).map(([k, v]) => [k, String(v).toUpperCase()]))

puts "=" * 60
puts "COMMON STRING METHODS"
puts "=" * 60

str = "  Hello, Ruby World!  "

puts str.strip                  # "Hello, Ruby World!"   — JS: str.trim()
puts str.downcase               # "  hello, ruby world!  " — JS: str.toLowerCase()
puts str.upcase                 # "  HELLO, RUBY WORLD!  " — JS: str.toUpperCase()
puts str.length                 # character count — JS: str.length
puts str.include?("Ruby")       # true — JS: str.includes("Ruby")
puts str.strip.split(" ").inspect  # ["Hello,", "Ruby", "World!"] — JS: str.trim().split(" ")
puts str.strip.gsub("Ruby", "JS")  # replace ALL occurrences — JS: str.replaceAll("Ruby", "JS")
puts str.strip.sub("Ruby", "JS")   # replace FIRST occurrence — JS: str.replace("Ruby", "JS")
puts str.strip.reverse             # "!dlroW ybuR ,olleH" — JS: str.split("").reverse().join("")
puts str.strip.chars.inspect       # splits into individual chars — JS: str.split("")
puts str.strip.start_with?("Hello") # true — JS: str.startsWith("Hello")
puts str.strip.end_with?("!")       # true — JS: str.endsWith("!")

# Joining an array of strings
words = ["Ruby", "is", "fun"]
puts words.join(" ")            # "Ruby is fun" — JS: words.join(" ")

# String interpolation (like JS template literals)
name = "Bob"
puts "Hello, #{name}!"          # JS: `Hello, ${name}!`

puts "=" * 60
puts "QUICK REFERENCE TABLE (see comments above for details)"
puts "=" * 60
puts <<~TABLE
  Array:  push/<<, pop, shift, unshift, each, each_with_index,
          map, select, reject, reduce/inject, find, include?,
          sort, reverse, uniq, sum, min, max, join, compact, flatten

  Hash:   [], []=, fetch, delete, merge, key?/has_key?, keys, values,
          each, each_key, each_value, map, select, transform_values

  String: strip, upcase, downcase, include?, split, join, gsub, sub,
          reverse, chars, start_with?, end_with?, length
TABLE
