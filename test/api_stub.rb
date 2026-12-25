require 'webmock/test_unit'

module Ginseng
  module YouTube
    # YouTube Data API の応答を `test/fixture` の見本に差し替える (#9)。
    # ⚠ 見本は公式の仕様に沿って手で書いたもの。本物との突き合わせは `live_test.rb` が受け持つ。
    module APIStub
      API_KEY = 'TESTKEY'.freeze
      API_KEY_PATH = '/google/api/key'.freeze

      # 見本に無い問い合わせは、網へ出さずに失敗させる。
      def setup
        super
        WebMock.disable_net_connect!
        @config_backup = config_class.instance.to_h.slice(API_KEY_PATH)
        config_class.instance[API_KEY_PATH] = API_KEY
      end

      def teardown
        config_class.instance.delete(API_KEY_PATH)
        config_class.instance.update(@config_backup)
        WebMock.reset!
        WebMock.allow_net_connect!
        super
      end

      # ⚠ クエリは丸ごと一致で見る（`part` が欠けると、本物は統計などを返さない）。
      def stub_api(resource, query, name)
        stub = WebMock.stub_request(:get, "https://www.googleapis.com/youtube/v3/#{resource}")
        stub.with(query: query.merge('key' => API_KEY))
        return stub_body(stub, fixture("#{name}.json"))
      end

      def stub_body(stub, body)
        return stub.to_return(status: 200, body:, headers: {'Content-Type' => 'application/json'})
      end

      def stub_video(id, name)
        return stub_api('videos', {'part' => 'snippet,statistics', 'id' => id}, name)
      end

      def stub_channel(id, name)
        return stub_api('channels', {'part' => 'snippet', 'id' => id}, name)
      end
    end
  end
end
