class IdObfuscator
  # Use Rails.application.secret_key_base as the encryption key
  # This ensures the obfuscation is consistent across the application
  ENCRYPTION_KEY = Rails.application.secret_key_base[0..31]

  class << self
    def encode(id)
      return nil if id.nil?

      # Convert ID to string and pad with zeros to ensure consistent length
      id_str = id.to_s.rjust(8, "0")

      # Create a shorter obfuscation using a simple but secure approach
      # We'll use a combination of XOR with a key and base36 encoding
      key = ENCRYPTION_KEY[0..7].bytes
      id_bytes = id_str.bytes

      # XOR the ID with the key (cycling the key if needed)
      xored = id_bytes.map.with_index do |byte, index|
        byte ^ key[index % key.length]
      end

      # Convert to base36 for shorter representation
      combined = xored.pack("C*").unpack("H*").first.to_i(16)
      combined.to_s(36).upcase
    end

    def decode(obfuscated_id)
      return nil if obfuscated_id.blank?

      begin
        # Convert from base36 back to hex
        combined = obfuscated_id.downcase.to_i(36)
        hex_string = combined.to_s(16)

        # Ensure even length for hex string
        hex_string = "0#{hex_string}" if hex_string.length.odd?

        # Convert hex to bytes
        xored = [ hex_string ].pack("H*").bytes

        # XOR with the same key to decode
        key = ENCRYPTION_KEY[0..7].bytes
        id_bytes = xored.map.with_index do |byte, index|
          byte ^ key[index % key.length]
        end

        # Convert back to string and then to integer
        id_str = id_bytes.pack("C*")
        id_str.to_i
      rescue => e
        Rails.logger.error "Error decoding obfuscated ID: #{e.message}"
        raise ArgumentError, "Invalid obfuscated ID"
      end
    end
  end
end
