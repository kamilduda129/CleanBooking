import consumer from "channels/consumer"

window.ConversationCable = {
  subscription: null,
  subscribe(conversationId, onReceived) {
    if (this.subscription) this.subscription.unsubscribe();
    this.subscription = consumer.subscriptions.create(
      { channel: "ConversationChannel", conversation_id: conversationId },
      {
        received(data) {
          console.log("Received via cable:", data);
          if (onReceived) onReceived(data);
        }
      }
    );
  },
  sendMessage(conversationId, content) {
    if (this.subscription) {
      this.subscription.send({ conversation_id: conversationId, content: content });
    }
  }
};
