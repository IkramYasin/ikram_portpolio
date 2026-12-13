import '../models/portfolio_data.dart';
import 'seo_metadata_stub.dart'
    if (dart.library.html) 'seo_metadata_web.dart'
    as metadata;

void updatePortfolioSeo(PortfolioData data) {
  metadata.updatePortfolioSeo(data);
}
