require "rails_helper"

RSpec.describe OldTeamsController, type: :routing do
  describe "routing" do
    it "routes to #ranks" do
      expect(get: "/old_teams/ranks").to route_to("old_teams#ranks")
    end

    it "routes to #show" do
      expect(get: "/old_teams/1").to route_to("old_teams#show", id: "1")
    end
  end
end
