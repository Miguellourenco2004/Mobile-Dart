import 'package:connectivity_plus/connectivity_plus.dart';

import 'connectivity_module.dart';


class Conecctivity extends ConnectivityModule{

  final Connectivity _connectivity = Connectivity();

  @override
  Future<bool> checkConnectivity()  async{

    final connectivity = await _connectivity.checkConnectivity();

    return connectivity == ConnectivityResult.mobile || connectivity == ConnectivityResult.wifi;
  }



}