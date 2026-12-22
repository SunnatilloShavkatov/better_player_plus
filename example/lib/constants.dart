class Constants {
  const Constants._();

  // Bundled assets.
  static const String fileTestVideoUrl = 'testvideo.mp4';
  static const String fileTestVideoEncryptUrl = 'testvideo_encrypt.mp4';
  static const String fileExampleSubtitlesUrl = 'example_subtitles.srt';
  static const String logo = 'logo.png';

  // MP4.
  static const String bigBuckBunnyUrl =
      'https://storage.googleapis.com/exoplayer-test-media-0/BigBuckBunny_320x180.mp4';
  static const String bunnyClipUrl =
      'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/720/Big_Buck_Bunny_720_10s_1MB.mp4';
  static const String sintelTrailerUrl = 'https://media.w3.org/2010/05/sintel/trailer.mp4';
  static const String beeUrl = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
  static const String butterflyUrl = 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';
  static const String verticalVideoUrl = 'https://www.exit109.com/~dnn/clips/RW20seconds_1.mp4';
  static const Map<String, String> exampleResolutionsUrls = {
    '360p': 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4',
    '720p': bunnyClipUrl,
    '1080p': 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/1080/Big_Buck_Bunny_1080_10s_1MB.mp4',
  };

  // HLS.
  static const String hlsTestStreamUrl = 'https://mtoczko.github.io/hls-test-streams/test-group/playlist.m3u8';
  static const String hlsSubtitlesUrl = 'https://storage.googleapis.com/shaka-demo-assets/angel-one-hls/hls.m3u8';
  static const String hlsAudioUrl = 'https://cdn.theoplayer.com/video/elephants-dream/playlist.m3u8';

  // DASH, Android only.
  static const String dashStreamUrl = 'https://storage.googleapis.com/shaka-demo-assets/angel-one/dash.mpd';

  // DRM.
  static const String networkTestVideoEncryptUrl =
      'https://github.com/tinusneethling/betterplayer/raw/ClearKeySupport/example/assets/testvideo_encrypt.mp4';
  static const String widevineVideoUrl = 'https://storage.googleapis.com/wvmedia/cenc/h264/tears/tears_sd.mpd';
  static const String widevineLicenseUrl = 'https://proxy.uat.widevine.com/proxy?provider=widevine_test';
  static const String fairplayHlsUrl = 'https://fps.ezdrm.com/demo/hls/BigBuckBunny_320x180.m3u8';
  static const String fairplayCertificateUrl =
      'https://github.com/koldo92/betterplayer/raw/fairplay_ezdrm/example/assets/eleisure.cer';
  static const String fairplayLicenseUrl = 'https://fps.ezdrm.com/api/licenses/';

  // Images.
  static const String placeholderUrl = 'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl.jpg';
}
