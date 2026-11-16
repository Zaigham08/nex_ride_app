import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/network/dio_client.dart';
import 'package:nex_ride_app/features/locations/data/datasources/location_remote_data_source.dart';

void main() {
  const reverseResult = {
    'formatted_address': 'Assemblies of God, 180 Hasrat Mohani Road, Allama Iqbal Town, Model Town Tehsil 54570, Pakistan',
    'latitude': 31.507542,
    'longitude': 74.2876241,
    'city': 'Model Town Tehsil',
    'country': 'Pakistan',
    'postal_code': '54570',
    'place_id': 'example-place-id',
  };

  const autocompleteResults = [
    {
      'name': 'Minar-e-Pakistan',
      'formatted':
          'Minar-e-Pakistan, Circular Road, Karim Park, Lahore 54100, Pakistan',
      'latitude': 31.5925559,
      'longitude': 74.3094848,
      'place_id': 'example-autocomplete-id',
      'city': 'Lahore',
      'country': 'Pakistan',
    },
  ];

  late LocationRemoteDataSourceImpl dataSource;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final data = options.path.endsWith('/autocomplete')
              ? autocompleteResults
              : reverseResult;
          handler.resolve(
            Response(
              requestOptions: options,
              data: {'success': true, 'message': 'OK', 'data': data},
            ),
          );
        },
      ),
    );
    dataSource = LocationRemoteDataSourceImpl(DioClient(customDio: dio));
  });

  test('parses autocomplete results from the data list', () async {
    final results = await dataSource.autocomplete(text: 'Minar');

    expect(results, hasLength(1));
    expect(results.single.title, 'Minar-e-Pakistan');
    expect(results.single.address, autocompleteResults.single['formatted']);
    expect(results.single.latitude, 31.5925559);
    expect(results.single.city, 'Lahore');
  });

  test('parses a single geocode result from the data object', () async {
    final results = await dataSource.geocode(text: 'Assemblies of God');

    expect(results, hasLength(1));
    expect(results.single.address, reverseResult['formatted_address']);
    expect(results.single.postalCode, '54570');
  });

  test('parses the reverse-geocode data object', () async {
    final result = await dataSource.reverseGeocode(
      lat: 31.507542,
      lon: 74.2876241,
    );

    expect(result.title, reverseResult['formatted_address']);
    expect(result.address, reverseResult['formatted_address']);
    expect(result.latitude, 31.507542);
    expect(result.longitude, 74.2876241);
    expect(result.country, 'Pakistan');
    expect(result.placeId, 'example-place-id');
  });
}
