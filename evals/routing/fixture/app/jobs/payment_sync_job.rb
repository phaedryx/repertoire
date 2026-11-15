class PaymentSyncJob < ApplicationJob
  retry_on Timeout::Error
  def perform(customer_id)
    Stripe::Charge.create(customer: customer_id)
  end
end
