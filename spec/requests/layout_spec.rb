require "rails_helper"

RSpec.describe "Application layout", type: :request do
  let(:user) { create(:user) }

  describe "flash messages" do
    it "shows a notice as a dismissible toast that hides itself" do
      sign_in user

      follow_redirect!

      toast = response.body[/<div[^>]*role="status".*?<\/div>/m]
      expect(toast).to include("alert-success", 'data-controller="flash"', 'data-flash-autohide-value="true"')
      expect(response.body).to include('data-action="flash#close"', "Signed in successfully")
    end

    it "shows an alert as a toast that stays until closed" do
      get home_path
      follow_redirect!

      toast = response.body[/<div[^>]*role="alert".*?<\/div>/m]
      expect(toast).to include("alert-danger", 'data-flash-autohide-value="false"')
      expect(response.body).to include("You must be logged in")
    end

    it "keeps toasts out of Turbo's page cache so they don't come back on Back" do
      sign_in user
      follow_redirect!

      expect(response.body).to match(/<div[^>]*class="[^"]*flash-container[^"]*"[^>]*data-turbo-temporary/)
    end

    it "renders no toast container without messages" do
      get root_path

      expect(response.body).not_to include("flash-container")
    end
  end

  describe "confirmation dialog" do
    it "is in the page for Turbo confirmations" do
      sign_in user
      follow_redirect!

      expect(response.body).to include('id="confirm-dialog"', "data-confirm-dialog-message", 'value="confirm"')
    end
  end
end
