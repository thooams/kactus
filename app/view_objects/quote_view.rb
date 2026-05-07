class QuoteView
  def initialize(quote)
    @quote = quote
  end

  def status_label
    @quote.locked? ? "Validé" : "En cours d'édition"
  end
end
