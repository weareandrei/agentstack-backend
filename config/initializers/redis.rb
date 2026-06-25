require "redis"

REDIS = ENV["REDIS_URL"].present? ? Redis.new(url: ENV["REDIS_URL"]) : nil
