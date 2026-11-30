# The report of a consultation that is sent to the patient: the notes to send,
# shown as an HTML preview and downloaded as a PDF.
class ConsultationReport
  include PrintableDocument

  attr_reader :consultation

  delegate :patient, :date, :notes_to_send, to: :consultation

  def initialize(consultation)
    @consultation = consultation
  end

  def patient_name
    "#{patient.first_name} #{patient.last_name}"
  end

  def filename
    I18n.t("consultation_report.filename", patient: patient_name.parameterize, date: date.iso8601)
  end

  def to_html
    ApplicationController.render(template: "consultation_reports/show", layout: "report", assigns: { report: self })
  end
end
