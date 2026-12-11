import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/concert_poster_card.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/gig_states.dart';
import 'concert_details_screen.dart';

/// 7. Wishlist Screen — Saved upcoming shows with status filters, quick actions,
/// and dedicated empty state directing back to Discover.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key, required this.onExploreTap});

  final VoidCallback onExploreTap;

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final horizontal = AppSpacing.horizontalPadding(context);
    final allSaved = state.wishlistConcerts;

    final filtered = allSaved.where((c) {
      if (_statusFilter == 'All') return true;
      if (_statusFilter == 'Low Tickets') {
        return c.ticketStatus == TicketStatus.lowTickets;
      }
      if (_statusFilter == 'On Sale') {
        return c.ticketStatus == TicketStatus.onSale ||
            c.ticketStatus == TicketStatus.presale;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SAVED RADAR', style: AppTypography.labelCaps),
                        const SizedBox(height: 4),
                        Text('Wishlist', style: AppTypography.displayMedium),
                      ],
                    ),
                  ),
                  if (allSaved.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        state.clearWishlist();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cleared all saved shows.'),
                          ),
                        );
                      },
                      child: Text(
                        'Clear all',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (allSaved.isNotEmpty) ...[
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  children: ['All', 'On Sale', 'Low Tickets'].map((label) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GigFilterChip(
                        label: label,
                        selected: _statusFilter == label,
                        onTap: () => setState(() => _statusFilter = label),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: allSaved.isEmpty
                  ? EmptyStateView(
                      icon: Icons.bookmark_border_rounded,
                      title: 'No Shows Saved Yet',
                      subtitle:
                          'Bookmark upcoming tours from Discover to track ticket drops and countdowns here.',
                      actionLabel: 'Explore Concerts',
                      onAction: widget.onExploreTap,
                    )
                  : filtered.isEmpty
                      ? EmptyStateView(
                          icon: Icons.filter_list_off_rounded,
                          title: 'Nothing Under "$_statusFilter"',
                          subtitle:
                              'None of your wishlisted shows match this ticket filter right now.',
                          actionLabel: 'Show All Saved',
                          onAction: () =>
                              setState(() => _statusFilter = 'All'),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            4,
                            horizontal,
                            AppSpacing.bottomNavClearance,
                          ),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final concert = filtered[index];
                            return ConcertRowCard(
                              concert: concert,
                              heroPrefix: 'wishlist',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ConcertDetailsScreen(
                                      concertId: concert.id,
                                      heroPrefix: 'wishlist',
                                    ),
                                  ),
                                );
                              },
                              subtitleBadge: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  GigBadge(
                                    label: concert.ticketStatus.label,
                                    accentColor: concert.ticketStatus ==
                                            TicketStatus.lowTickets
                                        ? AppColors.warning
                                        : AppColors.violetMuted,
                                  ),
                                  Text(
                                    '\$${concert.startingPriceUsd}+',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                color: AppColors.surfaceElevated,
                                icon: const Icon(
                                  Icons.more_vert_rounded,
                                  color: AppColors.textMuted,
                                ),
                                onSelected: (action) {
                                  if (action == 'attend') {
                                    state.markAttended(concert.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Moved ${concert.artist} to Archive.',
                                        ),
                                      ),
                                    );
                                  } else if (action == 'remove') {
                                    state.toggleWishlist(concert.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'attend',
                                    child: Text('Mark as Attended'),
                                  ),
                                  PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Remove from Wishlist'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
