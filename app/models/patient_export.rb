# Everything stored about one patient, as a JSON file the osteopath can hand over
# when the patient asks for their data (RGPD art. 15 access, art. 20 portability).
# Notes are exported as plain text so the file is readable without the app.
class PatientExport
  PATIENT_FIELDS = %w[first_name last_name birth_date phone address created_at updated_at].freeze

  attr_reader :patient

  def initialize(patient, now: Time.current)
    @patient = patient
    @now = now
  end

  def filename
    name = "#{patient.first_name} #{patient.last_name}".parameterize
    I18n.t("patient_export.filename", patient: name, date: @now.to_date.iso8601)
  end

  def to_h
    {
      exported_at: @now,
      patient: patient.attributes.slice(*PATIENT_FIELDS),
      consultations: consultations.map { |consultation| consultation_data(consultation) }
    }
  end

  def to_json(*)
    JSON.pretty_generate(to_h.as_json)
  end

  private

  def consultations
    patient.consultations.with_all_rich_text.order(:date, :id)
  end

  def consultation_data(consultation)
    notes = Consultation::NOTES.index_with { |note| consultation.public_send(note).to_plain_text }
    { date: consultation.date, **notes, created_at: consultation.created_at, updated_at: consultation.updated_at }
  end
end
