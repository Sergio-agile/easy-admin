# A document for the patient, rendered as self-contained HTML with the practice's
# logo and printed to PDF. Includers define #to_html.
module PrintableDocument
  LOGO = Rails.root.join("app/assets/images/logo-infinito.png")

  # The PDF can't fetch assets, so the logo travels inside the HTML.
  def logo_data_uri
    "data:image/png;base64,#{Base64.strict_encode64(LOGO.binread)}"
  end

  def to_pdf
    PdfRenderer.render(to_html)
  end
end
