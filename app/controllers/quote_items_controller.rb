class QuoteItemsController < ApplicationController
  before_action :set_quote
  before_action :check_not_locked, only: %i[create update destroy]

  def cancel_edit
    @quote_item = @quote.quote_items.find(params.expect(:id))
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("quote_item_#{@quote_item.id}", partial: "quote_items/item_row", locals: { quote_item: @quote_item }),
          turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: false })
        ]
      end
      format.html { redirect_to edit_quote_path(@quote) }
    end
  end

  def cancel_new
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("new-quote-item-row", partial: "quote_items/new_item_row", locals: { quote: @quote }),
          turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: false })
        ]
      end
      format.html { redirect_to edit_quote_path(@quote) }
    end
  end

  def new
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("new-quote-item-row", partial: "quote_items/new_item_form_row", locals: { quote: @quote }),
          turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: true })
        ]
      end
      format.html { redirect_to edit_quote_path(@quote) }
    end
  end

  def create
    @quote_item = @quote.quote_items.build(quote_item_params)

    item_name = params[:item_name].to_s.strip
    if item_name.present?
      item = Item.find_by("LOWER(name) = ?", item_name.downcase) || Item.create(name: item_name)
      @quote_item.item = item
    end

    if @quote_item.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.before("new-quote-item-row", partial: "quote_items/item_row", locals: { quote_item: @quote_item }),
            turbo_stream.replace("new-quote-item-row", partial: "quote_items/new_item_row", locals: { quote: @quote }),
            turbo_stream.replace("quote-#{@quote.id}-summary", partial: "quotes/summary", locals: { quote: @quote.reload }),
            turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: false })
          ]
        end
        format.html { redirect_to edit_quote_path(@quote) }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("new-quote-item-row", partial: "quote_items/new_item_form_row", locals: { quote: @quote }), status: :unprocessable_entity
        end
        format.html { redirect_to edit_quote_path(@quote) }
      end
    end
  end

  def edit
    @quote_item = @quote.quote_items.find(params.expect(:id))
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("quote_item_#{@quote_item.id}", partial: "quote_items/form_row", locals: { quote_item: @quote_item }),
          turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: true })
        ]
      end
      format.html { redirect_to edit_quote_path(@quote) }
    end
  end

  def update
    @quote_item = @quote.quote_items.find(params.expect(:id))

    if @quote_item.update(quote_item_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("quote_item_#{@quote_item.id}", partial: "quote_items/item_row", locals: { quote_item: @quote_item }),
            turbo_stream.replace("quote-#{@quote.id}-summary", partial: "quotes/summary", locals: { quote: @quote.reload }),
            turbo_stream.replace("lock-quote-btn", partial: "quotes/lock_button", locals: { quote: @quote, disabled: false })
          ]
        end
        format.html { redirect_to edit_quote_path(@quote) }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("quote_item_#{@quote_item.id}", partial: "quote_items/form_row", locals: { quote_item: @quote_item }), status: :unprocessable_entity
        end
        format.html { redirect_to edit_quote_path(@quote) }
      end
    end
  end

  def destroy
    @quote_item = @quote.quote_items.find(params.expect(:id))
    @quote_item.destroy!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("quote_item_#{@quote_item.id}"),
          turbo_stream.replace("quote-#{@quote.id}-summary", partial: "quotes/summary", locals: { quote: @quote.reload })
        ]
      end
      format.html { redirect_to edit_quote_path(@quote) }
    end
  end

  private

  def set_quote
    @quote = Quote.find(params.expect(:quote_id))
  end

  def check_not_locked
    if @quote.locked?
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("modal", "<turbo-frame id=\"modal\"></turbo-frame>"), status: :unprocessable_entity
        end
        format.html { redirect_to quote_path(@quote), alert: "Devis validé" }
      end
    end
  end

  def quote_item_params
    params.expect(quote_item: [ :item_id, :quantity, :unit_price, :vat_rate ])
  end
end
