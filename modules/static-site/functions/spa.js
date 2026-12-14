// Client-side routes (/transfers, /auth/callback) have no object in the bucket: serve the app for any path whose
// last segment has no file extension. Only on the S3 behavior, so API errors keep their real status codes.
function handler(event) {
  var request = event.request;
  var last = request.uri.split('/').pop();
  if (last.indexOf('.') === -1) {
    request.uri = '/index.html';
  }
  return request;
}
