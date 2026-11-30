# Everything stored about one patient, for when the patient asks for their data:
# a readable PDF to hand over (RGPD art. 15, access) and a JSON file with the
# notes as plain text for moving the data elsewhere (art. 20, portability).
class PatientExport
  include PrintableDocument

  PATIENT_FIELDS = %w[first_name last_name birth_date phone address created_at updated_at].freeze

  attr_reader :patient, :exported_at

  def initialize(patient, now: Time.current)
    @patient = patient
    @exported_at = now
  end

  def patient_name
    "#{patient.first_name} #{patient.last_name}"
  end

  def filename(format)
    I18n.t("patient_export.filename", patient: patient_name.parameterize, date: exported_at.to_date.iso8601, extension: format)
  end

  # Oldest first, with the notes loaded.
  def consultations
    @consultations ||= patient.consultations.with_all_rich_text.order(:date, :id).to_a
  end

  def to_h
    {
      exported_at:,
      patient: patient.attributes.slice(*PATIENT_FIELDS),
      consultations: consultations.map { |consultation| consultation_data(consultation) }
    }
  end

  def to_json(*)
    JSON.pretty_generate(to_h.as_json)
  end

  def to_html
    ApplicationController.render(template: "patient_exports/show", layout: "report", assigns: { export: self })
  end

  private

  def consultation_data(consultation)
    notes = Consultation::NOTES.index_with { |note| consultation.public_send(note).to_plain_text }
    { date: consultation.date, **notes, created_at: consultation.created_at, updated_at: consultation.updated_at }
  end
end
