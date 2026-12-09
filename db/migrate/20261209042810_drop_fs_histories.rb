class DropFsHistories < ActiveRecord::Migration[8.1]
  def change
    drop_table :fs_histories
  end
end
