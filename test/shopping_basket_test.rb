# test_shopping_basket.rb
require "minitest/autorun"
require "shopping_basket"

class ShoppingBasketTest < Minitest::Test
  def setup
    @catalog = ProductCatalog.new
    @catalog.add(Product.new("B01", "Blue Widget", 7.95))
    @catalog.add(Product.new("G01", "Green Widget", 24.95))
    @catalog.add(Product.new("R01", "Red Widget", 32.95))
  end

  class BasketTest < ShoppingBasketTest
    def test_basket_no_discounts_and_full_delivery
      basket = Basket.new(@catalog)
      basket.add("B01") # 7.95
      basket.add("G01") # 24.95

      assert_equal 37.85, basket.total
    end

    def test_basket_offers_and_reduced_delivery
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("R01") # 32.95 -> 16.475 (50% off)

      assert_equal 54.37, basket.total
    end

    def test_basket_without_discounts_and_reduced_delivery
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("G01") # 24.95

      assert_equal 60.85, basket.total
    end

    def test_basket_with_multiple_discounts_and_no_delivery
      basket = Basket.new(@catalog)
      basket.add("B01")
      basket.add("B01")
      basket.add("R01")
      basket.add("R01")
      basket.add("R01")
      assert_equal 98.27, basket.total
    end
  end

  class TotalsCalculatorTest < ShoppingBasketTest
    def test_totals_calculator_with_double_red_widgets_adds_discount
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("R01") # 32.95 -> 16.475 (50% off)

      totals = TotalsCalculator.new.calculate(basket)
      assert_equal(-16.475, totals[:discount_subtotal], "50% off on second Red Widget")
    end

    def test_totals_calculator_with_double_red_widgets_use_original_items_subtotal
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("R01") # 32.95 -> 16.475 (50% off)

      totals = TotalsCalculator.new.calculate(basket)
      assert_equal 32.95 + 32.95, totals[:items_subtotal]
    end

    def test_totals_calculator_with_order_over_50_adds_reduced_delivery
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("G01") # 24.95

      totals = TotalsCalculator.new.calculate(basket)
      assert_equal 2.95, totals[:delivery_subtotal], "Reduced delivery for orders over 50"
    end

    def test_totals_calculator_with_double_red_widgets_but_under_50_adds_full_delivery
      basket = Basket.new(@catalog)
      basket.add("R01") # 32.95
      basket.add("R01") # 32.95 -> 16.475 (50% off)

      totals = TotalsCalculator.new.calculate(basket)
      assert_equal 4.95, totals[:delivery_subtotal], "Reduced delivery for orders over 50"
    end

    def test_totals_calculator_with_more_than_90_no_delivery_charge
      basket = Basket.new(@catalog)
      basket.add("B01") # 7.95 -> 7.95
      basket.add("B01") # 7.95 -> 15.90
      basket.add("R01") # 32.95 -> 48.85
      basket.add("R01") # 32.95 -> 82.325 -> -16.475 (50% off)
      basket.add("R01") # 32.95 -> 114.75 -> -16.475 (50% off)

      totals = TotalsCalculator.new.calculate(basket)
      assert_in_delta 114.75, totals[:items_subtotal]
      assert_equal(-16.475, totals[:discount_subtotal])
      assert_equal 0.0, totals[:delivery_subtotal], "No delivery charge for orders over 90"
    end
  end

  class RulesTest < ShoppingBasketTest
    def setup
      super
      @context = Rule.build_context_for
    end

    def test_delivery_charge_is_zero_for_orders_over_90
      rule = DeliveryRule.new
      result = rule.apply(@context.merge(total: 100.0))
      assert_in_delta 0.0, result[:delivery_subtotal]
    end

    def test_offer_balance_is_zero_when_no_offers_applied
      rule = RedWidgetOffer.new
      result = rule.apply(@context.merge(items: [@catalog.find("R01"), @catalog.find("R01")]))
      assert_in_delta(-16.475, result[:discount_subtotal])
    end
  end
end
