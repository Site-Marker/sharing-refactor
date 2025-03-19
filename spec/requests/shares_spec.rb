# frozen_string_literal: true

require 'rails_helper'

describe SharesController, type: :request do
  let(:user) { create(:user) }
  let(:another_user) { create(:user) }
  let(:project) { create(:project, user: user) }
  let(:another_project) { create(:project, user: another_user) }

  before do
    Share.delete_all
    sign_in(user) if user
  end

  describe 'POST /shares' do
    before do
      Share.delete_all
    end

    it 'creates a share' do
      expect do
        post '/shares.json',
             params: { share: { role: 'admin', shareable_id: project.id, shareable_type: 'Project', user_id: user.id } }
      end.to change(Share, :count).by(1)
    end

    it 'upserts a share' do
      share = create(:share, shareable: project, user: user, role: 'reader')
      expect do
        post '/shares.json',
             params: { share: { role: 'admin', shareable_id: project.id, shareable_type: 'Project', user_id: user.id } }
      end.to change(Share, :count).by(0)
      expect(Share.find(share.id).role).to eq('admin')
    end

    context 'when share is invalid' do
      it 'returns unprocessable entity' do
        post '/shares.json', params: { share: {} }
        expect(response).to be_unprocessable
      end
    end

    context 'when user is not signed in' do
      let(:user) { nil }

      it 'returns unauthorized' do
        post '/shares.json', params: { share: {} }
        expect(response).to be_unauthorized
      end
    end
  end

  describe 'GET /shares/:id' do
    let(:share) { create(:share, user:, shareable: project, role: 'admin') }

    it 'returns successful' do
      get "/shares/#{share.id}.json"
      expect(response).to be_successful
    end

    it 'returns the share' do
      get "/shares/#{share.id}.json"
      expect(JSON.parse(response.body)['id']).to eq(share.id)
    end

    context 'when another user owns the share' do
      let(:share) { create(:share, shareable: another_project) }

      it 'returns not found' do
        get "/shares/#{share.id}.json"
        expect(response).to be_not_found
      end
    end

    context 'when user is not signed in' do
      let(:user) { nil }
      let(:project) { create(:project) }

      it 'returns unauthorized' do
        get "/shares/#{project.id}.json"
        expect(response).to be_unauthorized
      end
    end
  end
end
