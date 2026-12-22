// The layout defers the content's images until the page is parsed and styled
// (snippets/defer-images.html). Load them now, because an image without
// dimensions that loads on scroll would move the target of in-page links. An
// image with a known ratio already holds its space, so it stays lazy.
const deferred = [...document.querySelectorAll("img[data-chulapa-deferred]")];
const reserved = new Set(deferred.filter((image) => image.offsetHeight > 0 && getComputedStyle(image).aspectRatio !== "auto"));
for (const image of deferred) {
  if (!reserved.has(image)) image.loading = "eager";
  image.removeAttribute("data-chulapa-deferred");
}
