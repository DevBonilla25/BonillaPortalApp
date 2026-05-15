class Carousel {
  String image;

  Carousel(this.image);
}

List<Carousel> carousels =
    carouselsData.map((item) => Carousel(item['image']!)).toList();

var carouselsData = [
  {"image": "assets/img/MóvilbannerPintBoni.png"},
  {"image": "assets/img/MóvilbannerFerret.png"},
  {"image": "assets/img/MóvilbannerElectIlum.png"},
  {"image": "assets/img/MóvilbannerNetcri.png"},
];
