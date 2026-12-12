import 'package:osama_marble/core/network/media_hosts.dart';

class MarbleItem {
  const MarbleItem({required this.id, required this.nameAr, required this.nameEn, required this.origin, required this.unit, required this.priceMin, required this.priceMax, required this.hasPrice, required this.thicknessCm, required this.finish, required this.pros, required this.cons, required this.imageUrl, required this.imageSourceUrl, required this.imageLicense, required this.sourceName, required this.sourceUrl, required this.priceDate, required this.note});
  final String id, nameAr, nameEn, origin, unit;
  final num? priceMin, priceMax, thicknessCm;
  final bool hasPrice;
  final String? finish, imageUrl, imageSourceUrl, imageLicense, sourceName, sourceUrl, priceDate, note;
  final List<String> pros, cons;
  factory MarbleItem.fromJson(Map<String, dynamic> j) => MarbleItem(
    id: '${j['id'] ?? ''}', nameAr: '${j['name_ar'] ?? ''}', nameEn: '${j['name_en'] ?? ''}', origin: '${j['origin'] ?? 'local'}', unit: '${j['unit'] ?? ''}',
    priceMin: j['price_egp_min'] as num?, priceMax: j['price_egp_max'] as num?, hasPrice: j['has_price'] == true, thicknessCm: j['thickness_cm'] as num?, finish: j['finish'] as String?,
    pros: (j['pros_ar'] as List? ?? const []).map((e) => '$e').toList(), cons: (j['cons_ar'] as List? ?? const []).map((e) => '$e').toList(),
    imageUrl: MediaHosts.imageUrlOrNull(j['image_url'] as String?), imageSourceUrl: j['image_source_url'] as String?, imageLicense: j['image_license'] as String?, sourceName: j['source_name'] as String?, sourceUrl: j['source_url'] as String?, priceDate: j['price_date'] as String?, note: j['note'] as String?,
  );
}