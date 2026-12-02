require "rails_helper"

RSpec.describe "Delete task" do
  let(:user) { create(:user) }

  before { sign_in user }

  let(:dialog) { find("#confirm-dialog[open]") }

  context "from the task list" do
    let!(:task) { create(:task, owner: user, title: "Remove me") }

    before do
      create(:task, owner: user, title: "Keep me")
      visit root_path
    end

    it "deletes the task after confirmation" do
      click_on "Delete Remove me"

      expect(dialog).to have_text("Delete “Remove me”? This action cannot be undone.")
      dialog.click_on "Delete task"

      expect(page).to have_current_path(root_path)
      expect(page).to have_no_text("Remove me")
      expect(page).to have_text("Keep me")
      expect(Task.exists?(task.id)).to be(false)
    end

    it "keeps the task when deletion is cancelled" do
      click_on "Delete Remove me"
      dialog.click_on "Cancel"

      expect(page).to have_no_css("#confirm-dialog[open]")
      expect(page).to have_text("Remove me")
      expect(Task.exists?(task.id)).to be(true)
    end
  end

  context "from the detail page" do
    let!(:task) { create(:task, owner: user, title: "Detail task") }

    before { visit task_path(task) }

    it "deletes the task after confirmation" do
      click_on "Delete Detail task"
      dialog.click_on "Delete task"

      expect(page).to have_current_path(root_path)
      expect(page).to have_text("No tasks yet")
    end

    it "keeps the task when deletion is cancelled" do
      click_on "Delete Detail task"
      dialog.click_on "Cancel"

      expect(page).to have_current_path(task_path(task))
      expect(Task.exists?(task.id)).to be(true)
    end
  end
end
