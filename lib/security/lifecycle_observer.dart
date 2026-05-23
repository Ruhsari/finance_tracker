import 'package:finance_trecker_ruhsari/session/app_session_cubit.dart';
import 'package:flutter/cupertino.dart';

class LifecycleService with WidgetsBindingObserver {
 final AppSessionCubit session;
 LifecycleService(this.session);
 void start() {
   WidgetsBinding.instance.addObserver(this);

 }
 @override
 void didChangeAppLifecyclesState(AppLifecycleState state) {
   if (state == AppLifecycleState.paused) {
     session.lock();
   }
   if (state == AppLifecycleState.resumed) {
     session.lock();
   }
 }
}
