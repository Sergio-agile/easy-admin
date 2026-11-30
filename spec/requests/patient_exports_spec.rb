require "rails_helper"

RSpec.describe "Patient data export", type: :request do
  let(:patient) { Patient.create!(first_name: "Ana", last_name: "López") }

  it "requires login" do
    get patient_export_path(patient, format: :json)

    expect(response).to redirect_to(root_path)
  end

  context "when logged in" do
    let(:user) { create(:user) }

    before { sign_in user }

    it "downloads the patient's data as a JSON file" do
      patient.consultations.create!(date: Date.new(2026, 3, 1), notes_before: "Dolor lumbar")

      get patient_export_path(patient, format: :json)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")
      expect(response.headers["Content-Disposition"]).to include("attachment", "datos-ana-lopez-")
      data = JSON.parse(response.body)
      expect(data.dig("patient", "first_name")).to eq("Ana")
      expect(data["consultations"].first["notes_before"]).to eq("Dolor lumbar")
    end

    it "downloads the patient's data as a readable PDF" do
      patient.consultations.create!(date: Date.new(2026, 3, 1), notes_before: "Dolor lumbar")

      get patient_export_path(patient, format: :pdf)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/pdf")
      expect(response.headers["Content-Disposition"]).to include("attachment", "datos-ana-lopez-")
      text = PDF::Reader.new(StringIO.new(response.body)).pages.map(&:text).join("\n")
      expect(text).to include("Datos del paciente", "Ana", "Consulta del 01-03-2026", "Dolor lumbar")
    end

    it "logs the export" do
      expect { get patient_export_path(patient, format: :json) }
        .to change { AccessLog.where(action: "patient_exported", user:, patient:).count }.by(1)
    end

    it "is linked from the patient page in both formats" do
      get patient_path(patient)

      expect(response.body).to include(patient_export_path(patient, format: :pdf), patient_export_path(patient, format: :json))
    end

    it "returns 404 for an unknown patient" do
      get patient_export_path(patient_id: 0, format: :json)

      expect(response).to have_http_status(:not_found)
    end
  end
end
