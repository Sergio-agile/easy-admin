require "rails_helper"

# Images pasted into consultation notes are shown through Active Storage
# variants (app/views/active_storage/blobs/_blob.html.erb), which need
# image_processing and ruby-vips.
RSpec.describe "Image variants" do
  it "resizes an attached image the way rich-text attachments are shown" do
    blob = ActiveStorage::Blob.create_and_upload!(
      io: File.open(Rails.root.join("app/assets/images/logo-infinito.png")), filename: "logo.png"
    )

    variant = blob.representation(resize_to_limit: [ 100, 100 ]).processed
    image = Vips::Image.new_from_buffer(variant.download, "")

    expect([ image.width, image.height ].max).to eq(100)
  end
end
