// /api/photos -> /photos: the API's routes have no /api prefix (CloudFront can't strip one by itself).
function handler(event) {
  var request = event.request;
  request.uri = request.uri.substring(4) || '/';
  return request;
}
