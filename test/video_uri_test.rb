require_relative 'api_stub'

module Ginseng
  module YouTube
    class VideoURITest < TestCase
      include APIStub

      def setup
        super
        stub_video('uFfsTeExwbQ', 'video')
        stub_video('mwJiuNq1eHY', 'music_video')
        @uri = VideoURI.parse('https://www.youtube.com/watch?v=uFfsTeExwbQ')
        @music_uri = VideoURI.parse('https://music.youtube.com/watch?v=mwJiuNq1eHY&list=RDAMVMmwJiuNq1eHY')
      end

      def test_id
        assert_equal('uFfsTeExwbQ', @uri.id)
        assert_equal('mwJiuNq1eHY', @music_uri.id)
      end

      def test_id=
        @uri.id = 'hogefuga'

        assert_equal('hogefuga', @uri.id)
      end

      # ⚠ `id=` のあとは、覚えていた応答を捨てて取り直す。
      def test_id_change_refetches
        assert_equal('uFfsTeExwbQ', @uri.data['id'])
        stub_video('mwJiuNq1eHY', 'music_video')
        @uri.id = 'mwJiuNq1eHY'

        assert_equal('mwJiuNq1eHY', @uri.data['id'])
      end

      def test_data
        assert_kind_of(Hash, @uri.data)
        assert_kind_of(Hash, @music_uri.data)
      end

      def test_title
        assert_equal('【キラキラ☆プリキュアアラモード】後期エンディング 「シュビドゥビ☆スイーツタイム」 （歌：宮本佳那子）', @uri.title)
        assert_equal('キミに100パーセント', @music_uri.title)
      end

      def test_channel
        assert_equal('プリキュア公式YouTubeチャンネル', @uri.channel)
        assert_equal('Kanako Miyamoto - Topic', @music_uri.channel)
        assert_equal('UCSsjL41NsyqSNNbanuI0htg', @uri.channel_id)
      end

      def test_artist
        assert_equal('プリキュア公式YouTubeチャンネル', @uri.artist)
        # ⚠ 自動生成の説明があれば、チャンネル名ではなく、英数字だけではない最初のタグを採る。
        assert_equal('宮本佳那子', @music_uri.artist)
      end

      def test_music?
        assert_false(@uri.music?)
        assert_predicate(@music_uri, :music?)
      end

      def test_image_uri
        assert_kind_of(Ginseng::URI, @uri.image_uri)
        assert_equal('https://i.ytimg.com/vi/uFfsTeExwbQ/sddefault.jpg', @uri.image_uri.to_s)
        # ⚠ `standard` は無い動画もある。次の大きさへ落ちる。
        assert_equal('https://i.ytimg.com/vi/mwJiuNq1eHY/hqdefault.jpg', @music_uri.image_uri.to_s)
      end

      def test_count
        assert_equal(12_345_678, @uri.count)
        assert_equal(54_321, @music_uri.count)
      end
    end
  end
end
