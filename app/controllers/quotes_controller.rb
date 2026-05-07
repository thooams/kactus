class QuotesController < ApplicationController
  before_action :set_quote, only: %i[edit update destroy lock edit_name name]

  def index
    @pagy, @quotes = pagy(Quote.recent, limit: 10)
  end

  def new
    @quote = Quote.new
  end

  def create
    @quote = Quote.new(quote_params)

    if @quote.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("quotes-list", partial: "quotes/quote_row", locals: { quote: @quote }),
            turbo_stream.replace("modal", "<turbo-frame id=\"modal\"></turbo-frame>")
          ]
        end
        format.html { redirect_to quotes_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { head :unprocessable_entity }
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit; end

  def update
    if @quote.update(quote_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("quote_#{@quote.id}", partial: "quotes/quote_row", locals: { quote: @quote }),
            turbo_stream.replace("modal", "<turbo-frame id=\"modal\"></turbo-frame>")
          ]
        end
        format.html { redirect_to quotes_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { head :unprocessable_entity }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @quote.destroy!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("quote_#{@quote.id}"),
          turbo_stream.replace("modal", "<turbo-frame id=\"modal\"></turbo-frame>")
        ]
      end
      format.html { redirect_to quotes_path }
    end
  end

  def edit_name
    redirect_to quotes_path if @quote.locked?
  end

  def name; end

  def lock
    @quote.update!(locked_at: Time.current) unless @quote.locked?

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("quote_#{@quote.id}", partial: "quotes/quote_row", locals: { quote: @quote }),
          turbo_stream.replace("modal", "<turbo-frame id=\"modal\"></turbo-frame>")
        ]
      end
      format.html { redirect_to quotes_path }
    end
  end

  private

  def set_quote
    @quote = Quote.find(params.expect(:id))
  end

  def quote_params
    params.expect(quote: [ :name ])
  end
end
