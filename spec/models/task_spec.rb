require "rails_helper"

RSpec.describe Task do
  describe "defaults" do
    it "starts as a medium-priority to-do" do
      task = described_class.new(title: "Write specs")

      expect(task).to have_attributes(status: "todo", priority: "medium")
    end

    it "stores the upper-case values used by the other sandboxes" do
      task = create(:task, status: :in_progress)

      expect(task.status_before_type_cast).to eq("IN_PROGRESS")
      expect(task.priority_before_type_cast).to eq("MEDIUM")
    end
  end

  describe "validations" do
    it "requires a title" do
      task = described_class.new(title: "   ")

      expect(task).not_to be_valid
      expect(task.errors.full_messages_for(:title)).to eq([ "Title is required" ])
    end

    it "limits the title to 200 characters" do
      expect(build(:task, title: "a" * 200)).to be_valid

      task = build(:task, title: "a" * 201)
      expect(task).not_to be_valid
      expect(task.errors.full_messages_for(:title)).to eq([ "Title must be 200 characters or less" ])
    end

    it "limits the description to 2000 characters" do
      expect(build(:task, description: "a" * 2000)).to be_valid

      task = build(:task, description: "a" * 2001)
      expect(task).not_to be_valid
      expect(task.errors.full_messages_for(:description)).to eq([ "Description must be 2000 characters or less" ])
    end

    it "rejects unknown statuses without raising" do
      task = build(:task, status: "ARCHIVED")

      expect(task).not_to be_valid
      expect(task.errors.full_messages_for(:status)).to eq([ "Status is not a valid status" ])
    end
  end

  describe "normalization" do
    it "strips the title and stores a blank description as nil" do
      task = create(:task, title: "  Trim me  ", description: "")

      expect(task).to have_attributes(title: "Trim me", description: nil)
    end
  end

  describe "database constraints" do
    it "rejects invalid statuses even when validations are skipped" do
      expect { create(:task).update_column(:status, "ARCHIVED") }
        .to raise_error(ActiveRecord::StatementInvalid, /tasks_status_check/)
    end
  end

  describe ".newest_first" do
    it "orders by creation time, newest first" do
      older = create(:task, created_at: 2.days.ago)
      newer = create(:task, created_at: 1.day.ago)

      expect(described_class.newest_first).to eq([ newer, older ])
    end
  end

  describe ".visible_to" do
    let(:alice) { create(:user) }
    let!(:alices_task) { create(:task, owner: alice) }
    let!(:bobs_task) { create(:task) }

    it "returns only the user's own tasks" do
      expect(described_class.visible_to(alice)).to contain_exactly(alices_task)
    end

    it "returns every task for admins" do
      expect(described_class.visible_to(create(:user, :admin))).to contain_exactly(alices_task, bobs_task)
    end
  end

  describe ".human_status" do
    it "returns the localized label" do
      expect(described_class.human_status(:in_progress)).to eq("In progress")
    end
  end
end
