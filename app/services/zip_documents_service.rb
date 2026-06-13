require 'zip'

class ZipDocumentsService
  def initialize(documents, client_name)
    @documents = documents
    @client_name = client_name
  end

  def call
    [generate_zip_buffer, generate_filename]
  end

  private

  def generate_filename
    safe_name = @client_name.to_s
                            .gsub(/[^\p{L}\p{N}\s]/u, "")
                            .strip
                            .gsub(/\s+/, "_")
    "Documentos_#{safe_name}_#{Date.today}.zip"
  end

  def generate_zip_buffer
    zip_data = Zip::OutputStream.write_buffer do |zip|
      @documents.each_with_index do |doc, index|
        begin
          binary = doc.file.download
          padded_index = (index + 1).to_s.rjust(2, "0")
          entry_name = "#{padded_index}_#{doc.document_type_label}_#{doc.original_filename}"
          entry_name = entry_name.gsub(/[\/\\]/, "_")
          zip.put_next_entry(entry_name)
          zip.write(binary)
        rescue => e
          Airbrake.notify(e, action: "ZipDocumentsService. ZIP: falha ao adicionar doc #{doc.id}: #{e.message}")
        end
      end
    end

    zip_data.rewind
    zip_data.read
  end
end