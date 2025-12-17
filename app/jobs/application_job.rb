# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class ApplicationJob < ActiveJob::Base
  # Automatically retry jobs that encountered a deadlock
  # retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError
end
