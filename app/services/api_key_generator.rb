require "securerandom"
require "digest"

class ApiKeyGenerator
  ACCOUNT_PREFIX = "agnt_acct_"
  PROJECT_PREFIX = "agnt_"

  def self.account_token
    "#{ACCOUNT_PREFIX}#{SecureRandom.hex(24)}"
  end

  def self.project_token
    "#{PROJECT_PREFIX}#{SecureRandom.hex(24)}"
  end

  def self.hash(token)
    Digest::SHA256.hexdigest(token)
  end

  def self.prefix(token, length = 12)
    token[0, length]
  end
end
