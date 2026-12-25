module Ginseng
  module YouTube
    class ChannelURI < Ginseng::URI
      include Package

      def initialize(options = {})
        super
        @service = you_tube_service_class.new
      end

      def id
        return path.split('/').last
      end

      def id=(id)
        self.path = "/channel/#{id}"
      end

      # 見つからなければ nil。⚠ **nil も覚える (#39)。** 覚えないと、項目を読むたびに API を呼んで割り当て量を使う。
      # ⚠ 失敗（例外）は覚えない。⚠ id と組で覚える — `id=` を通さずに URL を書き換えても取り直す。
      def data
        return @data if @fetched == [id]
        @data = @service.lookup_channel(id)
        @fetched = [id]
        return @data
      end

      def title
        return data&.dig('snippet', 'title')
      end
    end
  end
end
