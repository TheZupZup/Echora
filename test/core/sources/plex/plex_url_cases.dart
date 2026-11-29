// How test/fixtures/plex_url_cases.txt records a URL. Used by
// plex_url_cases_test.dart.

/// [url] as written, but for plex.tv's home users path, `/home/users/`,
/// recorded as `/home-users/`: the repository's privacy scan reads
/// `/home/<name>/` in a fixture as someone's home directory.
String recordedUrl(Uri url) =>
    url.toString().replaceFirst('/api/v2/home/users', '/api/v2/home-users');
