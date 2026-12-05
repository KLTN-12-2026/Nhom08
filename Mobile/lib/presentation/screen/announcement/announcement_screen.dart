import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/bloc/announcement/announcements_bloc.dart';
import 'package:trove/presentation/bloc/announcement/announcements_event.dart';
import 'package:trove/presentation/bloc/announcement/announcements_state.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/data/response/announcement/announcements_response.dart';
import 'package:trove/core/utils/format_date.dart';
import 'package:trove/presentation/widgets/custom_app_bar.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({Key? key}) : super(key: key);

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<AnnouncementsBloc>(
      create: (context) =>
          blocFactory.createAnnouncementsBloc()..add(FetchAnnouncements()),
      child: Scaffold(
        backgroundColor: backgroundPrimary,
        appBar: CustomAppBar(
          backgroundColor: backgroundPrimary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          title: 'Thông báo',
        ),
        body: BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
          builder: (context, state) {
            if (state is AnnouncementsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AnnouncementsError) {
              return Center(child: Text('Error: ${state.message}'));
            } else if (state is AnnouncementsLoaded) {
              final announcements = state.response.data ?? [];
              if (announcements.isEmpty) {
                return const Center(child: Text('Không có thông báo nào.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: announcements.length,
                itemBuilder: (context, index) {
                  return _buildAnnouncementItem(announcements[index]);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildAnnouncementItem(AnnouncementsData announcement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: backgroundSecondary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: FaIcon(
                  FontAwesomeIcons.bullhorn,
                  color: textColor,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          announcement.title ?? 'Thông báo',
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (announcement.createdAt != null)
                        Text(
                          formatDateFromIso(announcement.createdAt!),
                          style: const TextStyle(
                            color: textTertiary,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    announcement.content ?? '',
                    style: const TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
