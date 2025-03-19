FactoryBot.define do
  factory :share do
    user
    shareable { nil }
    role { 1 }
  end
end
