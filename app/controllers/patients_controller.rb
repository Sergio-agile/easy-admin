class PatientsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, only: :destroy
  before_action { sidemenu_active(:patients) }

  def index
    @patients = Patient.search(params[:term]).order(created_at: :desc).page(params[:page])
  end

  def show
    @patient = Patient.includes(:consultations).find(params[:id])
    log_access(:patient_viewed, patient: @patient)
  end

  def new
    @patient = Patient.new
  end

  def create
    @patient = Patient.new(patient_params)

    if @patient.save
      log_access(:patient_created, patient: @patient)
      redirect_to patient_path(@patient)
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @patient = Patient.find(params[:id])

    respond_to(&:turbo_stream)
  end

  def update
    @patient = Patient.find(params[:id])
    @patient.assign_attributes(patient_params)

    @result = @patient.save
    log_access(:patient_updated, patient: @patient) if @result

    respond_to(&:turbo_stream)
  end

  # Erasure on the patient's request (RGPD art. 17): the patient, their
  # consultations and notes. Access-log rows keep the patient's id but no data.
  def destroy
    patient = Patient.find(params[:id])

    Patient.transaction do
      patient.destroy!
      log_access(:patient_deleted, patient:)
    end

    redirect_to patients_path, notice: "Patient deleted", status: :see_other
  end

  def cancel_edit
    @patient = Patient.find(params[:id])

    respond_to(&:turbo_stream)
  end

  private

  def patient_params
    params.require(:patient).permit(:first_name, :last_name, :birth_date, :phone, :address, :email, :dni)
  end
end
