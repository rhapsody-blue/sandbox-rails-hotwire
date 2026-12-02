FactoryBot.define do
  factory :task do
    owner factory: :user
    sequence(:title) { |n| "Task #{n}" }
    description { "Task description" }
    status { :todo }
  end
end
