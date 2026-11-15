ActiveRecord::Schema[7.1].define(version: 2026_10_01_000000) do
  create_table "customers" do |t| t.string "name"; t.bigint "organization_id" end
  create_table "employees" do |t| t.bigint "customer_id"; t.bigint "jurisdiction_id"; t.date "hired_on" end
  create_table "jurisdictions" do |t| t.string "code" end
  create_table "packages" do |t| t.bigint "customer_id"; t.bigint "jurisdiction_id"; t.string "tier" end
  create_table "bundle_prices" do |t| t.bigint "package_id"; t.integer "cents" end
  create_table "access_grants" do |t| t.bigint "user_id"; t.bigint "resource_id"; t.integer "access_level" end
  create_table "line_items" do |t| t.bigint "bundle_id"; t.integer "cents" end
  add_index "packages", ["customer_id", "jurisdiction_id"], unique: true
end
