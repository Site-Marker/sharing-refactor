class CreateShares < ActiveRecord::Migration[7.1]
  def change
    create_table :shares do |t|
      t.references :user, null: false, foreign_key: true
      t.references :shareable, polymorphic: true, null: false
      t.integer :role

      t.timestamps
      t.index %i[user_id shareable_id shareable_type], unique: true
    end
  end
end
