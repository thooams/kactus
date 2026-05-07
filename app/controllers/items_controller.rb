class ItemsController < ApplicationController
  def index
    q = params[:q].to_s.strip
    @items = if q.present?
               Item.where("LOWER(name) LIKE ?", "%#{q.downcase}%").limit(20)
    else
               Item.limit(20)
    end
    @query = q
  end

  def create
    name = params.dig(:item, :name).to_s.strip

    if name.blank?
      render json: { error: "Name can't be blank" }, status: :unprocessable_entity
      return
    end

    item = Item.find_or_create_by(name: name)

    if item.persisted?
      render json: { id: item.id, name: item.name }
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
