require 'rails_helper'

RSpec.describe UsersController do
  describe '#create' do
    context 'the parameter "user[name]" is not blank' do
      it 'creates a new user' do
        post :create, params: { user: { name: 'John Doe' } }
        expect(User.last.name).to eq('John Doe')
      end

      it 'renders an empty response' do
        post :create, params: { user: { name: 'John Doe' } }
        expect(response.body).to eq('')
      end

      it 'renders a response with status 200' do
        post :create, params: { user: { name: 'John Doe' } }
        expect(response).to have_http_status(200)
      end
    end

    context 'the parameter "user[name]" is blank' do
      it 'does not create a new user' do
        expect {
          post :create, params: { user: { name: '' } }
        }.not_to change(User, :count)
      end

      it 'renders a json response' do
        post :create, params: { user: { name: '' } }
        expect(response.content_type).to eq('application/json')
      end

      it 'renders a response with status code 422' do
        post :create, params: { user: { name: '' } }
        expect(response.status).to eq(422)
      end

      it 'renders a json object {"errors": {"name": ["can\'t be blank"]}}' do
        post :create, params: { user: { name: '' } }
        expect(JSON.parse(response.body)).to eq({
          'errors' => {
            'name' => ["can't be blank"]
          }
        })
      end
    end
  end
end
