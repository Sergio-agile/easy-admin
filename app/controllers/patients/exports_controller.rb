# Downloads everything stored about a patient as JSON (see PatientExport).
class Patients::ExportsController < ApplicationController
  before_action :authenticate_user!

  def show
    patient = Patient.find(params[:patient_id])
    export = PatientExport.new(patient)
    log_access(:patient_exported, patient:)

    send_data export.to_json, filename: export.filename, type: :json, disposition: :attachment
  end
end
