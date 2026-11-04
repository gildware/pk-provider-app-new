import 'package:panun_kaergar_provider/feature/category/model/sub_category_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses provider childes API payload without position/created_at', () {
    final model = ServiceSubCategoryModel.fromJson({
      'id': '716233b9-7954-4262-a79e-8df58a6a3090',
      'parent_id': '028602bc-174a-41f9-b583-ae8f4850e646',
      'name': 'Air Conditioners',
      'image': '2026-03-19-69bb844a61367.webp',
      'image_full_path': 'https://example.com/img.webp',
      'description': 'Expert air conditioner services',
      'is_active': 1,
      'is_subscribed': 1,
      'services_count': 4,
      'subscription_pending': 0,
      'pending_subscription_action': null,
      'services': [
        {'id': '07d83084-21d9-48ca-bce2-643a4cdd38dc', 'is_active': 1},
      ],
    });

    expect(model.name, 'Air Conditioners');
    expect(model.servicesCount, 4);
    expect(model.services, isNull);

    final withServices = ServiceSubCategoryModel.fromJson({
      'id': '716233b9-7954-4262-a79e-8df58a6a3090',
      'name': 'Air Conditioners',
      'is_active': 1,
      'services_count': 1,
      'services': [
        {'id': '07d83084-21d9-48ca-bce2-643a4cdd38dc', 'is_active': 1, 'name': 'Test'},
      ],
    }, parseEmbeddedServices: true);
    expect(withServices.services, hasLength(1));
  });
}
