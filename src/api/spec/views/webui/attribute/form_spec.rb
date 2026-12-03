# Renders the real attribute form, which uses cocoon's link_to_add_association for nested values.
RSpec.describe 'webui/attribute/_form' do
  let(:attrib_type) { create(:attrib_type, value_count: nil) }
  let(:attribute) { Attrib.new(attrib_type: attrib_type, project: create(:project)) }

  before do
    allow(view).to receive(:index_attribs_path).and_return('/attribs')
    render partial: 'webui/attribute/form', locals: { attribute: attribute, allowed_values: [], issue_trackers: nil }
  end

  it 'renders the cocoon link to add a nested value' do
    expect(rendered).to have_css('a.add_fields[data-association="value"]', text: 'Add a value')
  end
end
