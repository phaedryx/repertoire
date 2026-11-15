class AccessGrant < ApplicationRecord
  enum :access_level, { deny: 0, read: 1, write: 2 }
end
