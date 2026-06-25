class Project < ApplicationRecord
  belongs_to :account
  has_many :logs, dependent: :destroy

  validates :name, presence: true
end
