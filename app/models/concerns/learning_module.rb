# Scratch file for learning mixins. Run directly with:
#   ruby app/models/concerns/learning_module.rb
# (Not meant to be autoloaded by Zeitwerk — it defines multiple constants.)

module LearningModule
  def foo
    puts "foo"
  end
end

module AnotherModule
  def bar
    puts "bar"
  end
end

class Demo
  include LearningModule
  extend AnotherModule
end

puts "== original demo =="
demo = Demo.new # => "foo"
demo.foo
Demo.bar # => "bar"
puts Demo.ancestors.inspect
puts Demo.singleton_class.ancestors.first(3).inspect
puts

# ---------------------------------------------------------------------------
# INCLUDE
# Module methods become INSTANCE methods. The module is inserted directly
# ABOVE the class in the lookup chain -> the class's own method wins if both
# define the same method.
# ---------------------------------------------------------------------------
module Includable
  def say_hello
    "hello from include"
  end
end

class IncludeDemo
  include Includable
end

puts "== include =="
puts IncludeDemo.ancestors.inspect
puts IncludeDemo.new.say_hello
puts

# ---------------------------------------------------------------------------
# EXTEND
# Module methods become SINGLETON methods. Extending a class -> class-level
# ("static") methods. Extending an individual object -> methods just on that
# object. Extended modules do NOT show up in .ancestors, only in
# .singleton_class.ancestors.
# ---------------------------------------------------------------------------
module Extendable
  def say_hello
    "hello from extend"
  end
end

class ExtendDemo
  extend Extendable
end

puts "== extend (on class) =="
puts ExtendDemo.singleton_class.ancestors.inspect
puts ExtendDemo.say_hello
puts

plain_object = Object.new
plain_object.extend(Extendable)

puts "== extend (on a single object) =="
puts plain_object.singleton_class.ancestors.inspect
puts plain_object.say_hello
puts

# ---------------------------------------------------------------------------
# PREPEND
# Module is inserted BELOW the class... meaning it is checked FIRST during
# method lookup, so it can override the class's own method and call `super`
# to reach the class's original implementation.
# ---------------------------------------------------------------------------
module Prependable
  def say_hello
    "prepend says: #{super}!!!"
  end
end

class PrependDemo
  prepend Prependable

  def say_hello
    "hello from class"
  end
end

puts "== prepend =="
puts PrependDemo.ancestors.inspect
puts PrependDemo.new.say_hello
puts

# ---------------------------------------------------------------------------
# NAMESPACING
# Modules are also used to group related classes and avoid name collisions.
# Access a namespaced class with the `::` scope resolution operator.
# This use is unrelated to mixins -- Payments is never included/extended.
# ---------------------------------------------------------------------------
module Payments
  class CreditCard
    def charge(amount)
      "Charging $#{amount} to credit card"
    end
  end

  class PayPal
    def charge(amount)
      "Charging $#{amount} via PayPal"
    end
  end
end

puts "== namespacing (nested form) =="
puts Payments::CreditCard.new.charge(10)
puts Payments::PayPal.new.charge(20)
puts

# Compact form -- equivalent result, but Payments module must already exist
# (it does here, since it was opened above).
class Payments::Crypto
  def charge(amount)
    "Charging $#{amount} via Crypto"
  end
end

puts "== namespacing (compact form) =="
puts Payments::Crypto.new.charge(30)
puts

# GOTCHA: nested form vs compact form differ in constant lookup (Module.nesting).
module Shop
  TAX_RATE = 0.08

  class Order        # nested form: lexical scope includes Shop
    def tax
      TAX_RATE        # found via Shop, no need to qualify
    end
  end
end

class Shop::Invoice   # compact form: lexical scope is just top-level
  def tax
    TAX_RATE          # NameError! must write Shop::TAX_RATE instead
  end
end

puts "== nesting gotcha =="
puts Shop::Order.new.tax
begin
  Shop::Invoice.new.tax
rescue NameError => e
  puts "Shop::Invoice#tax raised: #{e.message}"
end
puts

# ---------------------------------------------------------------------------
# ACCESS CONTROL: public / private / protected
# Unlike C++, Ruby doesn't check "which class is the caller in" -- it checks
# HOW the method is called (with vs without an explicit receiver), plus,
# for protected, whether the caller is an instance of the same class/subclass.
# ---------------------------------------------------------------------------
class BankAccount
  def initialize(balance)
    @balance = balance
  end

  # PUBLIC (default) -- callable from anywhere, with or without a receiver.
  def display_balance
    "Balance: #{balance}"
  end

  # PROTECTED -- callable WITH an explicit receiver, but only from another
  # instance method of the same class (or a subclass). Classic use case:
  # comparing internal state between two instances of the same type.
  def richer_than?(other_account)
    balance > other_account.balance # explicit receiver (other_account) -- ok, protected allows this
  end

  # public method that internally calls a private method with no receiver
  def reveal_pin
    secret_pin
  end

  protected

  def balance
    @balance
  end

  # PRIVATE -- callable only WITHOUT an explicit receiver (implicit self).
  private

  def secret_pin
    "1234"
  end
end

acc1 = BankAccount.new(100)
acc2 = BankAccount.new(50)

puts "== public =="
puts acc1.display_balance

puts "== protected =="
puts acc1.richer_than?(acc2) # true -- allowed: caller is inside a BankAccount instance method
begin
  acc1.balance # NoMethodError -- external call uses an explicit receiver
rescue NoMethodError => e
  puts "acc1.balance raised: #{e.message}"
end

puts "== private =="
puts acc1.reveal_pin # ok -- reveal_pin calls secret_pin with no receiver
begin
  acc1.secret_pin # NoMethodError -- private method called with an explicit receiver
rescue NoMethodError => e
  puts "acc1.secret_pin raised: #{e.message}"
end

# Ruby 2.7+ relaxed the rule slightly: a private method CAN be called with
# an explicit receiver if that receiver is exactly `self`.
class SelfCallDemo
  def call_with_self
    self.hidden # allowed since Ruby 2.7, ONLY for literal `self`
  end

  private

  def hidden
    "hidden method called"
  end
end
puts SelfCallDemo.new.call_with_self

# `send` bypasses private/protected entirely -- there is no true encapsulation
# in Ruby the way C++ enforces it at compile time.
puts "== bypass with send =="
puts acc1.send(:secret_pin)
