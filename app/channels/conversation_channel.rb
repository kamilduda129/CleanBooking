class ConversationChannel < ApplicationCable::Channel
  def subscribed
    conversation_id = params[:conversation_id]
    stream_from "conversation_#{conversation_id}"
  end

  def receive(data)
    conversation = Conversation.find(data["conversation_id"])
    sender_type = "AdminUser"
    sender_id = AdminUser.first.id

    if Message.rate_limited?(conversation_id: conversation.id, sender_type: sender_type, sender_id: sender_id)
      transmit({ error: "You are sending messages too quickly. Please wait a few seconds before sending more." })
      return
    end

    message = conversation.messages.create(
      content: data["content"],
      sender_type: sender_type,
      sender_id: sender_id
    )
    if message.persisted?
      ActionCable.server.broadcast("conversation_#{conversation.id}", {
        id: message.id,
        content: message.content,
        sender_type: message.sender_type,
        sender_id: message.sender_id,
        created_at: message.created_at.strftime("%-I:%M %p")
      })
    else
      transmit({ error: message.errors.full_messages.join(", ") })
    end
  end
end
