# Complements gitlab_status_reporter_spec.rb: that spec replaces the Gitlab client with a spy,
# this one lets the real gitlab gem build and send the HTTP request (stubbed with WebMock).
RSpec.describe GitlabStatusReporter, type: :service do
  describe '#call with the real Gitlab client' do
    subject(:report) { described_class.new(event_payload, event_subscription_payload, 'XYCABC', 'pending', workflow_run).call }

    let(:workflow_run) { create(:workflow_run_gitlab, token: create(:workflow_token, string: 'XYCABC')) }
    let(:event_payload) { { project: 'home:danidoni', package: 'hello_world', repository: 'openSUSE_Tumbleweed', arch: 'x86_64' } }
    let(:event_subscription_payload) { { scm: 'gitlab', project_id: '26_212_710', commit_sha: '123456789' } }
    let!(:status_request) do
      stub_request(:post, %r{/api/v4/projects/26_212_710/statuses/123456789})
        .to_return(status: 201, body: '{}', headers: { 'Content-Type' => 'application/json' })
    end

    before { report }

    it 'posts the commit status with the private token' do
      expect(status_request.with(headers: { 'Private-Token' => 'XYCABC' }, body: hash_including('state' => 'pending'))).to have_been_requested
    end
  end
end
