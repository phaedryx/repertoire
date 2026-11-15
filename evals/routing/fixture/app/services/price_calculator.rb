class PriceCalculator
  def call(package, discount)
    tmp = package.bundle_prices.sum(:cents)
    tmp2 = tmp - discount
    tmp2
  end
end
