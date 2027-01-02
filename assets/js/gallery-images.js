// Load the remaining slides after the page unless the reader saves data.
const images = document.querySelectorAll('.chulapa-carousel-img[loading="lazy"]');
const load = () => {
  for (const image of images) image.loading = "eager";
};
if (!navigator.connection?.saveData) {
  if (document.readyState === "complete") load();
  else addEventListener("load", load, { once: true });
}
