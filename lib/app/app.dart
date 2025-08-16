import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import 'package:vinsup_infotech/services/route/route_manager.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      child: GetMaterialApp(
        title: 'Vinsup Infotech',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: VinsupTheme.white
        ),
        initialRoute: '/splashscreen',
        getPages: VinsupRouteManager.routes,
      ),
    );
  }
}
