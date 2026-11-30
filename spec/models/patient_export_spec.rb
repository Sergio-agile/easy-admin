require "rails_helper"

RSpec.describe PatientExport do
  let(:now) { Time.zone.local(2026, 12, 1, 10, 0) }
  let(:patient) do
    Patient.create!(first_name: "Ana", last_name: "López Ruiz", birth_date: "1980-05-02",
                    phone: "600111222", address: "Calle Mayor 1")
  end

  it "includes the patient's details and every consultation's notes, oldest first, as plain text" do
    patient.consultations.create!(date: Date.new(2026, 3, 1), notes_before: "<p>Dolor <b>lumbar</b></p>",
                                  notes_after: "Mejor", notes_to_send: "Estiramientos")
    patient.consultations.create!(date: Date.new(2025, 9, 1), notes_before: "Primera visita")

    data = JSON.parse(described_class.new(patient, now:).to_json)

    expect(Time.iso8601(data["exported_at"])).to eq(now)
    expect(data["patient"]).to include("first_name" => "Ana", "last_name" => "López Ruiz", "birth_date" => "1980-05-02",
                                       "phone" => "600111222", "address" => "Calle Mayor 1")
    expect(data["consultations"].pluck("date")).to eq(%w[2025-09-01 2026-03-01])
    expect(data["consultations"].last).to include("notes_before" => "Dolor lumbar", "notes_after" => "Mejor",
                                                  "notes_to_send" => "Estiramientos")
    expect(data["consultations"].first).to include("notes_after" => "", "notes_to_send" => "")
  end

  it "exports a patient with no consultations" do
    data = JSON.parse(described_class.new(patient, now:).to_json)

    expect(data["consultations"]).to eq([])
  end

  it "names the file after the patient, the export date and the format" do
    export = described_class.new(patient, now:)

    expect(export.filename(:json)).to eq("datos-ana-lopez-ruiz-2026-12-01.json")
    expect(export.filename(:pdf)).to eq("datos-ana-lopez-ruiz-2026-12-01.pdf")
  end

  describe "#to_html" do
    it "is a readable document in Spanish with every consultation, oldest first, keeping the notes' formatting" do
      patient.consultations.create!(date: Date.new(2026, 3, 1), notes_before: "<p>Dolor <b>lumbar</b></p>",
                                    notes_to_send: "Estiramientos")
      patient.consultations.create!(date: Date.new(2025, 9, 1), notes_before: "Primera visita")

      html = described_class.new(patient, now:).to_html

      expect(html).to include("Datos del paciente", "Ana", "López Ruiz", "1980-05-02", "600111222", "Calle Mayor 1",
                              "Fecha de la exportación: 01-12-2026", "Notas antes de la sesión",
                              "Notas enviadas al paciente", "Dolor <b>lumbar</b>", "data:image/png;base64,")
      expect(html.index("Consulta del 01-09-2025")).to be < html.index("Consulta del 01-03-2026")
      expect(html).not_to include("Notas después de la sesión")
    end

    it "says so when there are no consultations" do
      expect(described_class.new(patient, now:).to_html).to include("No hay consultas registradas.")
    end

    it "escapes the patient's details" do
      patient.update!(address: "<script>alert(1)</script>")

      expect(described_class.new(patient, now:).to_html).not_to include("<script>alert(1)</script>")
    end
  end
end
