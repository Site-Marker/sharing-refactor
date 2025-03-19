# frozen_string_literal: true

require 'rails_helper'

describe CommentsController, type: :request do
  let(:user) { create(:user) }
  let(:another_user) { create(:user) }
  let(:project) { create(:project, user: user) }
  let(:report) { create(:report, user: user, project: project) }

  before do
    sign_in(user) if user
  end

  describe 'POST /comments' do
    it 'creates a comment' do
      expect do
        post '/comments.json',
             params: { comment: { body: 'hi', commentable_id: report.id,
                                  commentable_type: 'Report', user_id: user.id } }
      end.to change(Comment, :count).by(1)
    end

    context 'when comment is invalid' do
      it 'returns unprocessable entity' do
        post '/comments.json', params: { comment: {} }
        expect(response).to be_unprocessable
      end
    end

    context 'when user is not signed in' do
      let(:user) { nil }

      it 'returns unauthorized' do
        post '/comments.json', params: { comment: {} }
        expect(response).to be_unauthorized
      end
    end
  end

  describe 'GET /comments/:id' do
    let(:comment) { create(:comment, user:, commentable: project, body: 'testing') }

    it 'returns successful' do
      get "/comments/#{comment.id}.json"
      expect(response).to be_successful
    end

    it 'returns the comment' do
      get "/comments/#{comment.id}.json"
      expect(JSON.parse(response.body)['id']).to eq(comment.id)
    end

    context 'when another user owns the comment' do
      let(:comment) { create(:comment, commentable: project, user: another_user) }

      it 'returns successful' do
        get "/comments/#{comment.id}.json"
        expect(response).to be_successful
      end
    end

    context 'when user is not signed in' do
      let(:user) { nil }
      let(:project) { create(:project) }

      it 'returns unauthorized' do
        get "/comments/#{project.id}.json"
        expect(response).to be_unauthorized
      end
    end
  end
end
