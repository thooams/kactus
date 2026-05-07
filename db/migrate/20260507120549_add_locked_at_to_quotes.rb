class AddLockedAtToQuotes < ActiveRecord::Migration[8.1]
  def change
    add_column :quotes, :locked_at, :datetime
  end
end
