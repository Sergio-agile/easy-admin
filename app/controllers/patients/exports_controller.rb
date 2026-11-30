# Downloads everything stored about a patient, as a PDF to hand over or as
# JSON for portability (see PatientExport).
class Patients::ExportsController < ApplicationController
  before_action :authenticate_user!

  def show
    patient = Patient.find(params[:patient_id])
    export = PatientExport.new(patient)
    log_access(:patient_exported, patient:)

    respond_to do |format|
      format.pdf { send_data export.to_pdf, filename: export.filename(:pdf), type: :pdf, disposition: :attachment }
      format.json { send_data export.to_json, filename: export.filename(:json), type: :json, disposition: :attachment }
    end
  end
end
