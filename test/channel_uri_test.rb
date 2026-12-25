require_relative 'api_stub'

module Ginseng
  module YouTube
    class ChannelURITest < TestCase
      include APIStub

      def setup
        super
        stub_channel('UCSsjL41NsyqSNNbanuI0htg', 'channel')
        @uri = ChannelURI.parse('https://www.youtube.com/channel/UCSsjL41NsyqSNNbanuI0htg')
      end

      def test_id
        assert_equal('UCSsjL41NsyqSNNbanuI0htg', @uri.id)
      end

      def test_id=
        @uri.id = 'hogefuga'

        assert_equal('hogefuga', @uri.id)
      end

      # ⚠ `id=` のあとは、覚えていた応答を捨てて取り直す。
      def test_id_change_refetches
        assert_equal('UCSsjL41NsyqSNNbanuI0htg', @uri.data['id'])
        stub_channel('hogefuga', 'empty')
        @uri.id = 'hogefuga'

        assert_nil(@uri.data)
      end

      # 見つからないチャンネルは、例外ではなく nil。API を呼ぶのは 1 回だけ (#39)。
      def test_not_found
        stub = stub_channel('missing', 'empty')
        uri = ChannelURI.parse('https://www.youtube.com/channel/missing')

        assert_nil(uri.title)
        assert_nil(uri.data)
        assert_requested(stub, times: 1)
      end

      # 🔴 **`id=` を通さずに URL を書き換えても取り直す (#39)。**
      def test_path_change_refetches
        stub_channel('missing', 'empty')
        uri = ChannelURI.parse('https://www.youtube.com/channel/missing')

        assert_nil(uri.title)
        uri.path = '/channel/UCSsjL41NsyqSNNbanuI0htg'

        assert_equal('プリキュア公式YouTubeチャンネル', uri.title)
      end

      # ⚠ 失敗は覚えない。次に読むと取り直す。
      def test_failures_are_not_remembered
        WebMock.stub_request(:get, /channels/).to_return(status: 403)
        assert_raise(Ginseng::GatewayError) {@uri.title}
        stub_channel('UCSsjL41NsyqSNNbanuI0htg', 'channel')

        assert_predicate(@uri.title, :present?)
      end

      def test_data
        assert_kind_of(Hash, @uri.data)
      end

      def test_title
        assert_equal('プリキュア公式YouTubeチャンネル', @uri.title)
      end
    end
  end
end
