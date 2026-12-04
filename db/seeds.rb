def add_pledge(path)
    number = path.basename(".md").to_s
    text = path.read(encoding: "UTF-8")
    version = PledgeVersion.find_or_create_by!(number: number) { |row| row.text = text }
    return if version.text == text

    if version.signatures.exists? && ENV["FORCE"] != "1"
      raise "Signed pledge #{number} has changed. Save the revision under a new version, or set FORCE=1."
    end
    PledgeVersion.where(id: version.id).update_all(text: text)
end

if Rails.env == 'test'
  PledgeVersion.transaction do
    add_pledge(Pathname("pledges/1.0.0.md"))
  end
else
  PledgeVersion.transaction do
    Rails.root.glob("pledges/*.md").each do |path|
      add_pledge(path)
    end
  end
end
