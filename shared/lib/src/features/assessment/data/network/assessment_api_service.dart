class AssessmentApiService {
  const AssessmentApiService({
    this.tokenServerBaseUrl = 'http://localhost:8080',
  });

  final String tokenServerBaseUrl;

  Uri tokenUri({required String userId, required String role}) {
    return Uri.parse(
      '$tokenServerBaseUrl/token',
    ).replace(queryParameters: {'userId': userId, 'role': role});
  }
}
