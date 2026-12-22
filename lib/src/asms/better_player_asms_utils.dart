import 'package:better_player_plus/src/asms/better_player_asms_data_holder.dart';
import 'package:better_player_plus/src/core/better_player_utils.dart';
import 'package:better_player_plus/src/hls/better_player_hls_utils.dart';
import 'package:better_player_plus/src/io/platform_io.dart';

///Base helper class for ASMS parsing.
class BetterPlayerAsmsUtils {
  const new _();

  static const String _hlsExtension = 'm3u8';
  static const String _dashExtension = 'mpd';

  ///Check if given url is HLS / DASH-type data source.
  static bool isDataSourceAsms(String url) => isDataSourceHls(url) || isDataSourceDash(url);

  ///Check if given url is HLS-type data source.
  static bool isDataSourceHls(String url) => url.contains(_hlsExtension);

  ///Check if given url is DASH-type data source.
  static bool isDataSourceDash(String url) => url.contains(_dashExtension);

  ///Parse playlist based on type of stream.
  static Future<BetterPlayerAsmsDataHolder> parse(String data, String masterPlaylistUrl) =>
      BetterPlayerHlsUtils.parse(data, masterPlaylistUrl);

  ///Request data from given uri along with headers. May return null if resource
  ///is not available or on error.
  static Future<String?> getDataFromUrl(String url, [Map<String, String?>? headers]) async {
    try {
      return await fetchString(url, headers: headers);
    } on Exception catch (exception) {
      BetterPlayerUtils.log('GetDataFromUrl failed: $exception for ${url.split('?').first}');
      return null;
    }
  }
}
