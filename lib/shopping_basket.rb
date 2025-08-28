# frozen_string_literal: true

class Product
  attr_reader :code, :name, :price

  def initialize(code, name, price)
    @code = code
    @name = name
    @price = price
  end
end

class ProductCatalog
  def initialize
    @products = {}
  end

  def add(product)
    @products[product.code] = product
  end

  def find(code)
    @products.fetch(code)
  end
end

class Rule
  def apply(context)
    raise NotImplementedError, "Subclasses must implement apply method"
  end

  def self.build_context_for(**overrides)
    {total: 0.0, items: [], details: []}.merge(overrides)
  end
end

class SubtotalRule < Rule
  def apply(context)
    context[:items_subtotal] ||= 0.0
    items_subtotal = context[:items].sum(&:price)

    context[:total] += items_subtotal
    context[:items_subtotal] += items_subtotal
    context[:details] << {type: :items_subtotal, value: items_subtotal}
    context
  end
end

class DeliveryRule < Rule
  def apply(context)
    context[:delivery_subtotal] ||= 0.0

    delivery_cost = calculate_delivery(context[:total])

    context[:total] += delivery_cost

    # Update current branch (delivery_subtotal) cache
    context[:delivery_subtotal] += delivery_cost

    # Log delivery cost detail
    context[:details] << {type: :delivery, value: delivery_cost}

    context
  end

  private

  def calculate_delivery(items_subtotal)
    return 4.95 if items_subtotal < 50
    return 2.95 if items_subtotal < 90
    0.00
  end
end

class RedWidgetOffer < Rule
  def apply(context)
    context[:discount_subtotal] ||= 0.0

    red_widgets = context[:items].select { |item| item.code == "R01" }
    return context if red_widgets.length < 2

    discount = (red_widgets.length / 2) * (red_widgets.first.price * 0.5)
    context[:total] -= discount
    context[:discount_subtotal] -= discount
    context[:details] << {type: :discount, value: -discount}
    context
  end
end

class TotalsCalculator
  def initialize(rules = nil)
    @rules = rules || [SubtotalRule.new, RedWidgetOffer.new, DeliveryRule.new]
  end

  def calculate(basket)
    basket_totals = Rule.build_context_for(items: basket.items)

    @rules.each { |rule| rule.apply(basket_totals) }

    basket_totals.freeze
  end
end

class Basket
  attr_reader :items, :catalog, :rules

  def initialize(catalog)
    @catalog = catalog
    @items = []
  end

  def add(product_code)
    product = @catalog.find(product_code)
    @items << product
  end

  def total(totals_calculator = TotalsCalculator.new)
    totals = totals_calculator.calculate(self)
    totals[:total].floor(2)
  end
end
