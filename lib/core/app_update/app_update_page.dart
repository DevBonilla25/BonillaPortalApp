import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bonilla_portal/core/app_update/app_update_info.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';

class AppUpdatePage extends StatelessWidget {
  const AppUpdatePage({
    super.key,
    required this.updateInfo,
  });

  final AppUpdateInfo updateInfo;

  Future<void> _openDownload(BuildContext context) async {
    final downloadUrl = updateInfo.downloadUrl.trim();
    if (downloadUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se ha configurado el enlace de descarga.'),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(downloadUrl);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El enlace de descarga configurado no es valido.'),
        ),
      );
      return;
    }

    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir el enlace de descarga.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.orange.shade900,
                Colors.orange.shade700,
                Colors.white,
                Colors.white,
              ],
              stops: const [0, .22, .22, 1],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 26, 28, 18),
                  child: FadeInUp(
                    duration: const Duration(milliseconds: 800),
                    child: Column(
                      children: [
                        /*
                        const Text(
                          'Portal Bonilla',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        */
                        Text(
                          updateInfo.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(30, 18, 30, 28),
                    child: Column(
                      children: [
                        const Spacer(),
                        FadeInUp(
                          duration: const Duration(milliseconds: 1000),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 178,
                                height: 178,
                                decoration: BoxDecoration(
                                  color: MyColors.primarycolor.withOpacity(.10),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                width: 136,
                                height: 136,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color.fromRGBO(225, 95, 27, .22),
                                      blurRadius: 28,
                                      offset: Offset(0, 14),
                                    ),
                                  ],
                                ),
                              ),
                              Image.asset(
                                'assets/img/icono_mascota.png',
                                width: 118,
                                height: 118,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 42),
                        FadeInUp(
                          duration: const Duration(milliseconds: 1150),
                          child: Text(
                            updateInfo.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF152033),
                              fontSize: 21,
                              height: 1.28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FadeInUp(
                          duration: const Duration(milliseconds: 1250),
                          child: Text(
                            'Version instalada ${updateInfo.currentBuildNumber}  -  requerida ${updateInfo.minimumBuildNumber}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: MyColors.secondyColorOpacity,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const Spacer(),
                        FadeInUp(
                          duration: const Duration(milliseconds: 1350),
                          child: SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: MaterialButton(
                              onPressed: () => _openDownload(context),
                              color: MyColors.secondyColor,
                              elevation: 0,
                              highlightElevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: const Text(
                                'DESCARGAR ACTUALIZACION',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FadeInUp(
                          duration: const Duration(milliseconds: 1450),
                          child: Text(
                            'Debes actualizar para continuar usando la aplicacion.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: MyColors.secondyColorOpacity,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
