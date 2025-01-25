String truncateWithEllipsis(String text, int maxLength) {
  if (text.length <= maxLength) {
    return text;
  }
  return "${text.substring(0, maxLength)}....";
}


bool isSvg(String assetName) {
  return assetName.endsWith(".svg");
}