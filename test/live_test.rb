module Ginseng
  module YouTube
    # 本物の YouTube Data API に問い合わせる (#9)。`config/local.yaml` に `/google/api/key` があるときだけ走る。
    # ⚠ **CI では走らない。** 仕様の変化に気づくためのものなので、版を上げる前などに手元で走らせる。
    # ⚠ 題名や再生回数は向こうの都合で変わるので、値は見ない。gem が読む項目が在ることだけを見る。
    class LiveTest < TestCase
      VIDEO_ID = 'uFfsTeExwbQ'.freeze
      MUSIC_VIDEO_ID = 'mwJiuNq1eHY'.freeze
      CHANNEL_ID = 'UCSsjL41NsyqSNNbanuI0htg'.freeze
      ATTRIBUTES = [:title, :channel, :channel_id, :artist].freeze

      def disable?
        return true unless config?('/google/api/key')
        return super
      end

      # ⚠ 差し替えを使うテストと一緒に読まれると、網が閉じたままのことがある。
      def setup
        super
        WebMock.allow_net_connect! if defined?(WebMock)
      end

      def test_videos
        [
          VideoURI.parse("https://www.youtube.com/watch?v=#{VIDEO_ID}"),
          VideoURI.parse("https://music.youtube.com/watch?v=#{MUSIC_VIDEO_ID}"),
        ].each do |uri|
          ATTRIBUTES.each do |method|
            assert_predicate(uri.send(method), :present?, method.to_s)
          end
          assert_kind_of(String, uri.data.dig('snippet', 'description'))
          assert_kind_of(Ginseng::URI, uri.image_uri)
          assert_predicate(uri.count, :positive?)
        end
      end

      def test_channel
        assert_predicate(ChannelURI.parse("https://www.youtube.com/channel/#{CHANNEL_ID}").title, :present?)
      end

      def test_search_channels
        assert_predicate(Service.new.search_channels('@precure').dig('id', 'channelId'), :present?)
      end
    end
  end
end
