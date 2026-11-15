class Package < ApplicationRecord
  belongs_to :customer
  belongs_to :jurisdiction
  has_many :bundle_prices
  def archive!
    update!(archived_at: Time.current)
  end
end
