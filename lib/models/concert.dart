import 'package:flutter/material.dart';

/// Visual motif rendered inside each bespoke concert poster card.
enum PosterMotif {
  eclipse,
  soundwave,
  prism,
  vinyl,
  spotlight,
  horizon,
}

/// Ticket availability status for upcoming concerts.
enum TicketStatus {
  onSale('On Sale'),
  lowTickets('Low Tickets'),
  presale('Presale'),
  soldOut('Sold Out');

  const TicketStatus(this.label);
  final String label;
}

/// Custom color palette and graphic motif for a concert poster.
class ConcertPosterStyle {
  const ConcertPosterStyle({
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.motif,
    required this.editionCode,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final PosterMotif motif;
  final String editionCode;
}

/// Ticket pricing tier shown on Concert Details.
class TicketTier {
  const TicketTier({
    required this.name,
    required this.section,
    required this.priceUsd,
    required this.perks,
    this.available = true,
  });

  final String name;
  final String section;
  final int priceUsd;
  final String perks;
  final bool available;
}

/// Personal live-music memory logged by the user for an attended show.
class JournalEntry {
  const JournalEntry({
    required this.concertId,
    required this.rating,
    required this.favoriteTrack,
    required this.moodTags,
    required this.companions,
    required this.spotInVenue,
    required this.memoryNote,
    required this.loggedAtLabel,
    this.highlightQuote = '',
  });

  final String concertId;
  final int rating;
  final String favoriteTrack;
  final List<String> moodTags;
  final String companions;
  final String spotInVenue;
  final String memoryNote;
  final String loggedAtLabel;
  final String highlightQuote;

  JournalEntry copyWith({
    int? rating,
    String? favoriteTrack,
    List<String>? moodTags,
    String? companions,
    String? spotInVenue,
    String? memoryNote,
    String? loggedAtLabel,
    String? highlightQuote,
  }) {
    return JournalEntry(
      concertId: concertId,
      rating: rating ?? this.rating,
      favoriteTrack: favoriteTrack ?? this.favoriteTrack,
      moodTags: moodTags ?? this.moodTags,
      companions: companions ?? this.companions,
      spotInVenue: spotInVenue ?? this.spotInVenue,
      memoryNote: memoryNote ?? this.memoryNote,
      loggedAtLabel: loggedAtLabel ?? this.loggedAtLabel,
      highlightQuote: highlightQuote ?? this.highlightQuote,
    );
  }
}

/// Core Concert entity used across Home, Discover, Wishlist, Archive, and Details.
class Concert {
  const Concert({
    required this.id,
    required this.artist,
    required this.tourName,
    required this.genre,
    required this.venue,
    required this.city,
    required this.dateLabel,
    required this.shortDate,
    required this.year,
    required this.doorsTime,
    required this.showTime,
    required this.description,
    required this.supportActs,
    required this.setlist,
    required this.ticketStatus,
    required this.startingPriceUsd,
    required this.ticketTiers,
    required this.posterStyle,
    this.isFeatured = false,
    this.isPast = false,
    this.daysUntil,
  });

  final String id;
  final String artist;
  final String tourName;
  final String genre;
  final String venue;
  final String city;
  final String dateLabel;
  final String shortDate;
  final int year;
  final String doorsTime;
  final String showTime;
  final String description;
  final List<String> supportActs;
  final List<String> setlist;
  final TicketStatus ticketStatus;
  final int startingPriceUsd;
  final List<TicketTier> ticketTiers;
  final ConcertPosterStyle posterStyle;
  final bool isFeatured;
  final bool isPast;
  final int? daysUntil;
}
