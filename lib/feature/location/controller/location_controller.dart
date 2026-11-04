import 'dart:ui';
import 'package:panun_kaergar_provider/helper/address_parse_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/location/model/address_format.dart';
import 'package:panun_kaergar_provider/feature/location/model/place_details_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';


enum Address {service, billing }

class LocationController extends GetxController  implements GetxService{
  final LocationRepo locationRepo;
  LocationController({required this.locationRepo});

  void refreshUi({bool notify = true}) {
    if (!notify || isClosed) return;
    update();
  }

  Position _position = Position(longitude: 0, latitude: 0, timestamp: DateTime.now(), accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, altitudeAccuracy: 0, headingAccuracy: 0);
  Position _pickPosition = Position(longitude: 0, latitude: 0, timestamp: DateTime.now(), accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, altitudeAccuracy: 0, headingAccuracy: 0);
  bool _loading = false;
  ServiceAddress _address =  ServiceAddress();
  ServiceAddress _pickAddress = ServiceAddress();


  final bool _isLoading = false;
  bool _buttonDisabled = true;

  GoogleMapController? _mapController;
  List<PredictionModel> _predictionList = [];
  int _positionUpdateSequence = 0;
  bool _skipNextPositionUpdate = false;

  bool get buttonDisabled => _buttonDisabled;
  List<PredictionModel> get predictionList => _predictionList;
  bool get isLoading => _isLoading;
  bool get loading => _loading;
  Position get position => _position;
  Position get pickPosition => _pickPosition;
  ServiceAddress get address => _address;
  ServiceAddress get pickAddress => _pickAddress;
  GoogleMapController? get mapController => _mapController;

  List<String> addressLabel= ['address_home', 'office', 'others'];
  String _selectedAddressLabel = "address_home";
  String get selectedAddressLabel => _selectedAddressLabel;

  var countryDialCode = "+880";

  Set<Marker> markers = HashSet<Marker>();
  Map<PolylineId, Polyline> polyLines = {};

  @override
  void onInit() {
    super.onInit();
    countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel.content?.countryCode??"BD").dialCode!;
  }


  Future<void> getCurrentLocation(bool fromAddress, {GoogleMapController? mapController, LatLng? defaultLatLng, bool notify = true}) async {
    if (notify) {
      _loading = true;
      refreshUi();
    }
    Position myPosition;
    try {
      await Geolocator.requestPermission();
      myPosition = await Geolocator.getCurrentPosition();
    } catch (e) {
      if (defaultLatLng != null) {
        myPosition = Position(
          latitude: defaultLatLng.latitude,
          longitude: defaultLatLng.longitude,
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          heading: 1,
          speed: 1,
          speedAccuracy: 1,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      } else {
        myPosition = Position(
          latitude: Get.find<SplashController>().configModel.content?.defaultLocation?.defaultLocation?.lat ?? 0.0,
          longitude: Get.find<SplashController>().configModel.content?.defaultLocation?.defaultLocation?.lon ?? 0.0,
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          heading: 1,
          speed: 1,
          speedAccuracy: 1,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      }
    }

    if (fromAddress) {
      _position = myPosition;
    } else {
      _pickPosition = myPosition;
    }
    if (mapController != null) {
      _skipNextPositionUpdate = true;
      await mapController.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(myPosition.latitude, myPosition.longitude), zoom: 16),
      ));
    }

    try {
      final address = await getAddressFromGeocode(LatLng(myPosition.latitude, myPosition.longitude));
      if (fromAddress) {
        _address = address;
      } else {
        _pickAddress = address;
        if (Get.isRegistered<SignUpController>()) {
          _notifySignUpController(address);
        }
      }
    } finally {
      _loading = false;
      if (notify) {
        refreshUi();
      }
    }
  }



  Future<void> updatePosition(CameraPosition position, {bool fromAddress = false}) async {
    if (_skipNextPositionUpdate) {
      _skipNextPositionUpdate = false;
      return;
    }
    final int sequence = ++_positionUpdateSequence;
    _loading = true;
    update();
    try {
      final updatedPosition = Position(
        latitude: position.target.latitude,
        longitude: position.target.longitude,
        timestamp: DateTime.now(),
        heading: 1,
        accuracy: 1,
        altitude: 1,
        speedAccuracy: 1,
        speed: 1,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
      if (fromAddress) {
        _position = updatedPosition;
      } else {
        _pickPosition = updatedPosition;
      }

      final address = await getAddressFromGeocode(LatLng(position.target.latitude, position.target.longitude));
      if (sequence != _positionUpdateSequence) return;

      if (fromAddress) {
        _address = address;
      } else {
        _pickAddress = address;
        if (Get.isRegistered<SignUpController>()) {
          _notifySignUpController(address);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('updatePosition error: $e');
      }
    } finally {
      if (sequence == _positionUpdateSequence) {
        _loading = false;
        if (!isClosed) {
          update();
        }
      }
    }
  }


  Future<ServiceAddress> setLocation(String placeID, String address, GoogleMapController? mapController) async {
    _loading = true;
    refreshUi();

    LatLng latLng = const LatLng(0, 0);

    ServiceAddress addressModel = ServiceAddress();
    addressModel.address = AddressParseHelper.stripPlusCodes(address);

    Response response = await locationRepo.getPlaceDetails(placeID);

    if(response.statusCode == 200) {
      PlaceDetailsModel placeDetails = PlaceDetailsModel.fromJson(response.body);
      final lat = placeDetails.content?.location?.latitude ?? 0;
      final lng = placeDetails.content?.location?.longitude ?? 0;
      if (lat != 0 || lng != 0) {
        latLng = LatLng(lat, lng);
      }

      addressModel.lat = latLng.latitude;
      addressModel.lon= latLng.longitude;

      final components = placeDetails.content?.addressComponents
          ?.map((component) => AddressComponents(
                longName: component.longName,
                shortName: component.shortName,
                types: component.types,
              ))
          .toList();
      AddressParseHelper.applyComponents(addressModel, components);
    }

    if (latLng.latitude == 0 && latLng.longitude == 0) {
      _loading = false;
      refreshUi();
      showCustomSnackBar('address_not_found'.tr, type: ToasterMessageType.error);
      return addressModel;
    }

    _pickPosition = Position(
        latitude: latLng.latitude, longitude: latLng.longitude,
        timestamp: DateTime.now(), accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1,
        altitudeAccuracy: 1, headingAccuracy: 1
    );

    _pickAddress = addressModel;

    if (Get.isRegistered<SignUpController>()) {
      _notifySignUpController(addressModel);
    }

    if(mapController != null){
      _skipNextPositionUpdate = true;
      await mapController.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: latLng, zoom: 17)),
      );
    }
    _loading = false;
    refreshUi();

    return addressModel;
  }



  Future<void> setMapController(GoogleMapController mapController) async {
    _mapController = mapController;
    refreshUi();
  }

  Future<ServiceAddress> getAddressFromGeocode(LatLng latLng) async {
    Response response = await locationRepo.getAddressFromGeocode(latLng);
    AddressFormat addressFormat;
    ServiceAddress address = ServiceAddress(
        address: 'Unknown Location Found'
    );
    if(response.statusCode == 200 && response.body['content']['status'] == 'OK') {

      addressFormat = AddressFormat.fromJson( response.body['content']['results'][0]);

      AddressParseHelper.applyComponents(address, addressFormat.addressComponents);
      address.address = AddressParseHelper.stripPlusCodes(addressFormat.formattedAddress);
      if (address.address == null || address.address!.trim().isEmpty) {
        address.address = [
          address.street,
          address.city,
          address.zipCode,
          address.country,
        ].where((part) => part != null && part.trim().isNotEmpty).join(', ');
      }
    }
    return address;
  }

  Future<List<PredictionModel>> searchLocation(BuildContext context, String text) async {
    if(text.isNotEmpty) {
      Response response = await locationRepo.searchLocation(text);
      if (response.body['response_code'] == "default_200" ) {
        _predictionList = [];
        try{
          response.body['content']['suggestions'].forEach((prediction) => _predictionList.add(PredictionModel.fromJson(prediction)));
        }catch(e) {
          showCustomSnackBar(response.body['content']['error']['message']);
        }
      } else {
      }
    }
    return _predictionList;
  }

  Future<Uint8List> convertAssetToUnit8List(String imagePath, {int width = 50}) async {
    ByteData data = await rootBundle.load(imagePath);
    Codec codec = await instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
  }

  void disableButton() {
    _buttonDisabled = true;
    refreshUi();
  }

  void setPlaceMark({ServiceAddress? addressModel,String? address, String? house, String? floor,String? city,String? country,String? zipCode,String? street,}) {

    if(addressModel !=null){
      _address = addressModel;
      _address.address = AddressParseHelper.stripPlusCodes(_address.address);
    }

    if(address != null){
      _address.address = AddressParseHelper.stripPlusCodes(address);
    }else if(house != null){
      _address.house = house;
    }else if(floor != null){
      _address.floor = floor;
    }else if(city != null){
      _address.city = city;
    } else if(country != null){
      _address.country = country;
    } else if(zipCode != null){
      _address.zipCode = zipCode;
    }else if(street != null){
      _address.street = street;
    }
  }

  void setUpdateAddress(ServiceAddress address){
    _position = Position(
      latitude: address.lat ?? 0, longitude: address.lon ?? 0, timestamp: DateTime.now(),
      altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, floor: 1, accuracy: 1,
      altitudeAccuracy: 1, headingAccuracy: 1,
    );
    _address.address = AddressParseHelper.stripPlusCodes(address.address);
  }


  Future<void> initializePickMapPosition(LatLng latLng, {GoogleMapController? mapController}) async {
    _pickPosition = Position(
      latitude: latLng.latitude,
      longitude: latLng.longitude,
      timestamp: DateTime.now(),
      accuracy: 1,
      altitude: 1,
      heading: 1,
      speed: 1,
      speedAccuracy: 1,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
    _loading = false;
    refreshUi();

    if (mapController != null) {
      _skipNextPositionUpdate = true;
      await mapController.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: latLng, zoom: 16)),
      );
    }

    await _resolvePickAddressFromLatLng(latLng);
  }

  Future<void> _resolvePickAddressFromLatLng(LatLng latLng) async {
    _loading = true;
    refreshUi();
    try {
      final address = await getAddressFromGeocode(latLng);
      _pickAddress = address;
      if (Get.isRegistered<SignUpController>()) {
        _notifySignUpController(address);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    } finally {
      _loading = false;
      refreshUi();
    }
  }

  void _notifySignUpController(ServiceAddress address) {
    Get.find<SignUpController>().syncAddressFromPickAddress(address);
  }

  void setPickedLocation({ServiceAddress? address,bool shouldUpdate = true}){
    if(address !=null){
      _pickAddress = address;
      _pickPosition = Position(longitude: address.lon ?? 0, latitude: address.lat ?? 0, timestamp: DateTime.now(), accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, altitudeAccuracy: 0, headingAccuracy: 0);
    }else{
      _pickAddress = ServiceAddress();
      _pickPosition = Position(longitude: 0, latitude: 0, timestamp: DateTime.now(), accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, altitudeAccuracy: 0, headingAccuracy: 0);
    }
    if(shouldUpdate){
      refreshUi();
    }
  }

  void updateAddressLabel({required String addressLabel, String addressLabelString = '', bool shouldUpdate = true}){

    if(addressLabel.contains("home")){
      _selectedAddressLabel = "address_home";
    }else{
      _selectedAddressLabel = addressLabel;
    }
    refreshUi(notify: shouldUpdate);
  }

  void setCountryCode({required String countryCode, bool shouldUpdate = false}){
    if(countryCode != ""){
      countryDialCode = countryCode;
    }
    refreshUi(notify: shouldUpdate);
  }

}


