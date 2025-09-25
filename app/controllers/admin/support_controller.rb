class Admin::SupportController < ApplicationController
  layout "admin"

  def index
    @page_title = "Customer Support"
    @conversations = Conversation.includes(:participants, :messages).order(updated_at: :desc)
  end

  def messages
    conversation = Conversation.includes(:messages).find(params[:conversation_id])
    render json: {
      messages: conversation.messages.order(:created_at).map do |msg|
        {
          id: msg.id,
          content: msg.content,
          sender_type: msg.sender_type,
          sender_id: msg.sender_id,
          created_at: msg.created_at.strftime("%-I:%M %p")
        }
      end
    }
  end
end
