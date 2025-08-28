# Shopping Basket

A lightweight, extensible shopping basket with support for pricing rules and delivery calculations.

## Quick Start

```ruby
# Setup
catalog = ProductCatalog.new
catalog.add(Product.new('R01', 'Red Widget', 32.95))

# Use
basket = Basket.new(catalog)
basket.add('R01')
basket.add('R01')  # Second one half price!
puts basket.total  # => Shows total with discounts and delivery
```

## Features

- **Simple API**: Just create, add items, and get the total
- **Flexible Rules**: Built-in support for special offers and delivery costs
- **Extensible**: Easily add custom pricing rules
- **Transparent**: Detailed breakdown of all calculations

## How It Works

### 1. Rule Processing

Rules are processed in sequence, each handling one part of the calculation:

1. Calculate subtotal of all items
2. Apply special offers (like 2nd red widget half price)
3. Add delivery costs

```ruby
# Customize the rule chain as needed
calculator = TotalsCalculator.new([
  SubtotalRule.new,     # Base prices
  RedWidgetOffer.new,   # Special offers
  DeliveryRule.new      # Shipping costs
])
```

### 2. Built-in Rules

- **SubtotalRule**: Sums up all item prices
- **RedWidgetOffer**: 50% off every second red widget
- **DeliveryRule**: Shipping costs based on order value:
  - < $50: $4.95
  - $50-90: $2.95
  - $90+: Free

### 3. Adding Custom Rules

```ruby
class WeekendSpecial < Rule
  def apply(context)
    # Your custom logic here
    context[:balance] -= discount_amount
    context
  end
end
```

## Design Patterns

### Chain of Responsibility
- Rules process the basket in sequence
- Each rule handles one responsibility
- Easy to add/remove rules without changing existing code

### Accumulator Pattern
- Shared context object passed between rules
- Each rule can read/modify the running total
- Built-in transaction history for debugging

## Testing

Run tests with: `bin/rake test` or `bundle exec ruby -Ilib -Itest test/shopping_basket_test.rb`
