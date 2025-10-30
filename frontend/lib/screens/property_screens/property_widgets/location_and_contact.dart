import 'package:flutter/material.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Helper function to launch phone or WhatsApp
Future<void> _launchContact(
  String type,
  String value,
  AppLocalizations l10n,
) async {
  if (value.isEmpty) return;

  Uri uri;
  if (type == "phone") {
    uri = Uri(scheme: 'tel', path: value);
  } else if (type == "whatsapp") {
    uri = Uri.parse('https://wa.me/$value');
  } else {
    return;
  }

  if (!await launchUrl(uri)) {
    throw '${l10n.couldNotLaunch} $value';
  }
}

Widget buildLocationAndContact(
  Map<dynamic, dynamic> propertyData,
  BuildContext context,
) {
  final location = propertyData['location'];
  final contact = propertyData['contact'];

  final l10n = AppLocalizations.of(context)!;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "${l10n.locationDetails}",
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _locationRow(
                Icons.location_city,
                "${l10n.city}",
                location['city'] ?? "",
              ),
              _locationRow(
                Icons.apartment,
                "${l10n.block}",
                location['block'] ?? "",
              ),
              _locationRow(
                Icons.sports_score_outlined,
                "${l10n.street}",
                location['street'],
              ),
              _locationRow(
                Icons.place,
                "${l10n.landmark}",
                location['landmark'],
              ),
            ],
          ),
        ),
      ),

      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Material(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                elevation: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Row(
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.userTie,
                          color: Colors.indigo,
                          size: 28,
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${l10n.agent}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              contact['agentName'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Material(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                elevation: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _launchContact("phone", contact['phone'], l10n),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Row(
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.phone,
                          color: Colors.indigo,
                          size: 28,
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${l10n.phone}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              contact['phone'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // WhatsApp row
              Material(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                elevation: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () =>
                      _launchContact("whatsapp", contact['whatsapp'], l10n),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Row(
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.whatsapp,
                          color: Colors.indigo,
                          size: 28,
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${l10n.whatsapp}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              contact['whatsapp'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Widget _locationRow(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      children: [
        Icon(icon, color: Colors.indigo),
        const SizedBox(width: 10),
        Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
        Flexible(
          child: Text(value, style: const TextStyle(color: Colors.black87)),
        ),
      ],
    ),
  );
}
