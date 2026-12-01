# frozen_string_literal: true

require "rails_helper"

describe "Organization settings", type: :system do
  let(:admin) { FactoryBot.create(:user) }
  let(:organization) { FactoryBot.create(:organization, links: ["https://circuitverse.org"]) }

  before do
    Flipper.enable(:organizations)
    FactoryBot.create(:organization_member, organization: organization, user: admin, role: :admin)
    login_as(admin, scope: :user)
  end

  after do
    Warden.test_reset!
  end

  it "clears all external links when every link row is removed" do
    visit settings_organization_path(organization)
    find(".organizations-remove-link-btn").click
    expect(page).to have_no_css(".organizations-link-item")
    click_button "Save changes"

    expect(page).to have_current_path(overview_organization_path(organization))
    expect(organization.reload.links).to eq([])
  end

  it "keeps the remaining links without storing blank values" do
    visit settings_organization_path(organization)
    click_button "organizations-add-link-btn"
    all("input[type='url']").last.set("https://github.com/CircuitVerse")
    click_button "Save changes"

    expect(page).to have_current_path(overview_organization_path(organization))
    expect(organization.reload.links).to eq(["https://circuitverse.org", "https://github.com/CircuitVerse"])
  end
end
