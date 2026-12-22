class Rikishi < ApplicationRecord
  has_one :fantasy_sumo_history

  def b202611
    fantasy_sumo_history&.b202611
  end
end
