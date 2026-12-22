import 'brief.dart';
import 'briefs/file_sync.dart';
import 'briefs/group_chat.dart';
import 'briefs/photo_feed.dart';
import 'briefs/ride_matching.dart';
import 'briefs/shared_document.dart';
import 'briefs/short_links.dart';
import 'briefs/ticket_sales.dart';
import 'briefs/video_sharing.dart';

/// Easiest first.
const briefs = <Brief>[
  shortLinks,
  photoFeed,
  groupChat,
  ticketSales,
  rideMatching,
  videoSharing,
  fileSync,
  sharedDocument,
];
