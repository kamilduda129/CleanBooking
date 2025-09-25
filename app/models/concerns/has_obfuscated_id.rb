module HasObfuscatedId
  extend ActiveSupport::Concern

  included do
    # Add a class method to find by obfuscated ID
    def self.find_by_obfuscated_id(obfuscated_id)
      return nil if obfuscated_id.blank?

      begin
        decoded_id = IdObfuscator.decode(obfuscated_id)
        find(decoded_id)
      rescue => e
        Rails.logger.error "Error decoding obfuscated ID #{obfuscated_id}: #{e.message}"
        nil
      end
    end

    # Override find to handle obfuscated IDs
    def self.find(id_or_obfuscated_id)
      if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
        find_by_obfuscated_id(id_or_obfuscated_id)
      else
        super
      end
    end
  end

  # Instance method to get obfuscated ID
  def obfuscated_id
    IdObfuscator.encode(id)
  end

  # Override to_param to use obfuscated ID
  def to_param
    obfuscated_id
  end
end
