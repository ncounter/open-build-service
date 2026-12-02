RSpec.describe PackageService::Templater do
  let(:user) { create(:confirmed_user, login: 'jane_doe', realname: 'Jane Doe', email: 'jane@example.com') }
  let(:project) { create(:project, name: 'home:jane_doe', title: 'Jane home') }
  let(:package) { create(:package, project: project, name: 'hello', title: 'Hello package') }
  let(:templater) { described_class.new(package: package, user: user, data: { 'version' => '1.2.3' }) }

  # Liquid is used for real here: the templates are parsed and rendered by Liquid::Template
  describe 'rendering a Liquid template' do
    it 'renders project, package, user and template drops' do
      rendered = templater.send(:render_liquid_string,
                                'Name: {{ package.name }}, project: {{ project.name }}, ' \
                                'user: {{ user.login }} <{{ user.email }}>, version: {{ template.version }}')

      expect(rendered).to eq('Name: hello, project: home:jane_doe, user: jane_doe <jane@example.com>, version: 1.2.3')
    end

    it 'supports Liquid control flow and filters' do
      rendered = templater.send(:render_liquid_string, '{% if package.title %}{{ package.title | upcase }}{% endif %}')

      expect(rendered).to eq('HELLO PACKAGE')
    end

    it 'renders unknown variables as empty strings' do
      expect(templater.send(:render_liquid_string, '[{{ unknown.value }}]')).to eq('[]')
    end
  end
end
