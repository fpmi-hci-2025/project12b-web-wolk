import '../models/audio_record.dart';

/// Mock audio records for listening practice using local assets
/// Using real MP3 files from assets/audio/ folder
final List<AudioRecord> mockAudioRecords = [
  const AudioRecord(
    id: 'a-1',
    title: 'Planning a Vacation',
    asset: 'assets/audio/en-planning-a-vacation-69.mp3',
    duration: '02:10',
    difficulty: 'intermediate',
  ),
  const AudioRecord(
    id: 'a-2',
    title: 'Caught in a Rainstorm',
    asset: 'assets/audio/en-caught-in-a-rainstorm-69.mp3',
    duration: '01:45',
    difficulty: 'beginner',
  ),
  const AudioRecord(
    id: 'a-3',
    title: 'A Job at a Retailer',
    asset: 'assets/audio/en-a-job-at-a-retailer-69.mp3',
    duration: '02:30',
    difficulty: 'intermediate',
  ),
];
