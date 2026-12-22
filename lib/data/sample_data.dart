import 'models.dart';

/// Everything the app shows comes from here. The sample user is Raka Pratama
/// and "today" is always Tuesday 22 December 2026, 15.42.
///
/// The numbers agree with each other across screens; `test/data_test.dart`
/// checks that.
abstract final class Sample {
  static const name = 'Raka Pratama';
  static const initials = 'RP';
  static final today = DateTime(2026, 12, 22);

  static const steps = 6482;
  static const sleepMinutes = 432;
  static const streakDays = 11;

  static const weekdays = ['Rab', 'Kam', 'Jum', 'Sab', 'Min', 'Sen', 'Sel'];

  /// Training minutes for 1 to 22 December. The last seven are "this week".
  static const december = [
    40, 0, 55, 30, 90, 50, 0, 38, 45, 28, 0, 85, 48, 20, 50, //
    52, 28, 40, 90, 45, 25, 38,
  ];
  static const decemberKm = 61.8;
  static const previousWeekMinutes = 276;

  static const yearSessions = 188;
  static const yearKm = 642.0;

  static const fourWeeks = [244, 263, 276, 318];
  static const months = [9.5, 11.0, 12.2, 10.4, 8.1, 12.9, 14.2, 15.0, 13.4, 16.1, 17.2, 15.0];

  /// Minutes per sport over 7 days, 4 weeks and 12 months.
  static const sportMinutes = [
    {Sport.gym: 90, Sport.badminton: 90, Sport.run: 73, Sport.swim: 40, Sport.yoga: 25},
    {Sport.run: 312, Sport.gym: 298, Sport.badminton: 270, Sport.swim: 131, Sport.yoga: 90},
    {
      Sport.run: 2790,
      Sport.gym: 2480,
      Sport.badminton: 2170,
      Sport.swim: 1120,
      Sport.yoga: 740,
    },
  ];

  /// Minutes per heart rate zone over the same three ranges.
  static const zoneMinutes = [
    [74, 108, 82, 43, 11],
    [268, 377, 281, 141, 34],
    [2230, 3160, 2420, 1210, 280],
  ];
  static const zoneNames = ['Pemanasan', 'Ringan', 'Aerobik', 'Ambang', 'Maksimal'];

  // Heart

  static const heartNow = 64;
  static const restingHeart = [
    62, 62, 61, 63, 62, 61, 61, 62, 60, 61, 61, 60, 62, 61, 60, //
    60, 59, 61, 60, 59, 60, 59, 59, 60, 58, 59, 59, 58, 59, 58,
  ];

  /// Lowest and highest rate for every hour from 00.00 to 15.00.
  static const heartHours = [
    (54, 62), (54, 60), (53, 61), (54, 63), (55, 66), (58, 82), (92, 148), (70, 118), //
    (64, 88), (62, 84), (63, 90), (62, 86), (66, 98), (64, 86), (62, 82), (60, 78),
  ];

  // Sleep

  static const nights = [6.8, 7.4, 6.2, 8.1, 7.9, 6.6, 7.2];

  /// Bedtimes as hours on a clock that keeps counting past midnight.
  static const bedtimes = [22.9, 22.6, 23.8, 22.2, 22.5, 23.4, 22.4];

  static const lastNight = <SleepSegment>[
    (stage: SleepStage.light, minutes: 22),
    (stage: SleepStage.deep, minutes: 38),
    (stage: SleepStage.light, minutes: 40),
    (stage: SleepStage.rem, minutes: 14),
    (stage: SleepStage.light, minutes: 48),
    (stage: SleepStage.deep, minutes: 30),
    (stage: SleepStage.light, minutes: 36),
    (stage: SleepStage.rem, minutes: 24),
    (stage: SleepStage.awake, minutes: 3),
    (stage: SleepStage.light, minutes: 52),
    (stage: SleepStage.deep, minutes: 16),
    (stage: SleepStage.light, minutes: 28),
    (stage: SleepStage.rem, minutes: 36),
    (stage: SleepStage.awake, minutes: 2),
    (stage: SleepStage.light, minutes: 24),
    (stage: SleepStage.rem, minutes: 24),
  ];

  // Food and body

  static const kcalTarget = 2200;
  static const meals = <Meal>[
    (name: 'Nasi uduk, telur, tempe orek', when: 'Sarapan, 07.15', kcal: 430),
    (name: 'Gado-gado dan nasi', when: 'Makan siang, 12.20', kcal: 560),
    (name: 'Pisang dan kopi susu', when: 'Camilan, 14.50', kcal: 210),
  ];
  static const macros = <Macro>[
    (name: 'Protein', eaten: 52, target: 110),
    (name: 'Karbo', eaten: 158, target: 282),
    (name: 'Lemak', eaten: 40, target: 70),
  ];

  /// Weekly weight, 6 October to 22 December.
  static const weights = [
    74.2,
    73.9,
    74.0,
    73.4,
    73.1,
    73.2,
    72.7,
    72.4,
    72.5,
    72.0,
    71.7,
    71.4,
  ];
  static const weightTarget = 69.0;

  // Program and challenges

  static const planKm = [12, 15, 18, 14, 20, 22, 24, 12];
  static const doneKm = [12, 14, 18, 15, 0, 0, 0, 0];
  static const planWeek = <PlanDay>[
    (
      day: 'Sen',
      date: '21',
      name: 'Yoga pemulihan',
      detail: '25 menit',
      done: true,
      today: false,
    ),
    (
      day: 'Sel',
      date: '22',
      name: 'Lari tempo 6 km',
      detail: '17.30, pace 5\'35" sampai 5\'45"',
      done: false,
      today: true,
    ),
    (
      day: 'Kam',
      date: '24',
      name: 'Interval 6 x 400 m',
      detail: 'Jeda jalan 90 detik',
      done: false,
      today: false,
    ),
    (
      day: 'Sab',
      date: '26',
      name: 'Badminton bebas',
      detail: 'Intensitas santai',
      done: false,
      today: false,
    ),
    (
      day: 'Min',
      date: '27',
      name: 'Lari panjang 10 km',
      detail: 'Pace santai, di atas 6\'00"',
      done: false,
      today: false,
    ),
  ];
  static const challengeKm = 100;

  /// The user's own entry comes from `AppState.standings`.
  static const rivals = <Rival>[
    (name: 'Dimas', km: 78.2, me: false),
    (name: 'Nisa', km: 59.4, me: false),
    (name: 'Bagas', km: 44.0, me: false),
  ];
  static const badges = <Award>[
    (mark: '10', name: 'Hari beruntun', earned: true),
    (mark: '8K', name: 'Lari terjauh', earned: true),
    (mark: '05', name: 'Lari sebelum subuh', earned: true),
    (mark: '50', name: 'Kilometer sebulan', earned: true),
    (mark: '100', name: 'Kilometer sebulan', earned: false),
    (mark: '10K', name: 'Lomba pertama', earned: false),
  ];

  // Activities, newest first

  static const activities = <Activity>[
    Activity(
      sport: Sport.gym,
      title: 'Gym badan atas',
      when: 'Hari ini, 06.10',
      date: 'Selasa 22 Desember, 06.10',
      primary: '38 mnt',
      secondary: '212 kkal',
      minutes: 38,
      stats: [
        (value: '38:00', label: 'durasi'),
        (value: '212', label: 'kkal'),
        (value: '14', label: 'set, 5 gerakan'),
        (value: '118', label: 'bpm rata-rata, puncak 148'),
      ],
      zones: [14, 15, 8, 1, 0],
      note: 'Bench press naik 2,5 kg. Set terakhir masih rapi.',
    ),
    Activity(
      sport: Sport.yoga,
      title: 'Yoga pemulihan',
      when: 'Kemarin, 19.30',
      date: 'Senin 21 Desember, 19.30',
      primary: '25 mnt',
      secondary: '74 kkal',
      minutes: 25,
      stats: [
        (value: '25:00', label: 'durasi'),
        (value: '74', label: 'kkal'),
        (value: '9', label: 'pose'),
        (value: '92', label: 'bpm rata-rata, puncak 108'),
      ],
      zones: [18, 7, 0, 0, 0],
      note: 'Pinggul masih kaku setelah lari panjang.',
    ),
    Activity(
      sport: Sport.run,
      title: 'Lari panjang GBK',
      when: 'Minggu, 05.48',
      date: 'Minggu 20 Desember, 05.48. 26 derajat, cerah',
      primary: '8,02 km',
      secondary: '45:27',
      minutes: 45,
      km: 8.02,
      stats: [
        (value: '8,02', label: 'kilometer'),
        (value: '45:27', label: 'waktu bergerak'),
        (value: '5\'40"', label: 'pace rata-rata per km'),
        (value: '152', label: 'bpm rata-rata, puncak 178'),
      ],
      zones: [2, 9, 18, 13, 3],
      splits: [352, 346, 343, 341, 338, 339, 333, 327],
      hasRoute: true,
      note: 'Kilometer terakhir paling cepat. Napas stabil sampai km 6.',
    ),
    Activity(
      sport: Sport.badminton,
      title: 'Badminton ganda',
      when: 'Sabtu, 19.00',
      date: 'Sabtu 19 Desember, 19.00',
      primary: '90 mnt',
      secondary: '684 kkal',
      minutes: 90,
      stats: [
        (value: '1:30:00', label: 'durasi'),
        (value: '684', label: 'kkal'),
        (value: '5', label: 'gim, menang 3'),
        (value: '136', label: 'bpm rata-rata, puncak 174'),
      ],
      zones: [12, 33, 30, 13, 2],
      note: 'Main di lapangan 2 bareng Dimas, Nisa, dan Bagas.',
    ),
    Activity(
      sport: Sport.swim,
      title: 'Renang gaya bebas',
      when: 'Jumat, 06.20',
      date: 'Jumat 18 Desember, 06.20',
      primary: '1.200 m',
      secondary: '40 mnt',
      minutes: 40,
      stats: [
        (value: '1.200', label: 'meter'),
        (value: '40:00', label: 'waktu'),
        (value: '3\'20"', label: 'per 100 m, termasuk jeda'),
        (value: '129', label: 'bpm rata-rata, puncak 158'),
      ],
      zones: [8, 18, 10, 4, 0],
      note: '24 putaran di kolam 50 meter.',
    ),
    Activity(
      sport: Sport.run,
      title: 'Lari interval',
      when: 'Kamis, 05.55',
      date: 'Kamis 17 Desember, 05.55. 25 derajat, mendung',
      primary: '5,20 km',
      secondary: '28:05',
      minutes: 28,
      km: 5.2,
      stats: [
        (value: '5,20', label: 'kilometer'),
        (value: '28:05', label: 'waktu bergerak'),
        (value: '5\'24"', label: 'pace rata-rata per km'),
        (value: '161', label: 'bpm rata-rata, puncak 184'),
      ],
      zones: [3, 4, 6, 9, 6],
      splits: [338, 322, 314, 317, 329],
      note: 'Enam kali 400 meter. Interval keempat paling berat.',
    ),
    Activity(
      sport: Sport.gym,
      title: 'Gym badan bawah',
      when: 'Rabu, 18.15',
      date: 'Rabu 16 Desember, 18.15',
      primary: '52 mnt',
      secondary: '305 kkal',
      minutes: 52,
      stats: [
        (value: '52:00', label: 'durasi'),
        (value: '305', label: 'kkal'),
        (value: '18', label: 'set, 6 gerakan'),
        (value: '121', label: 'bpm rata-rata, puncak 152'),
      ],
      zones: [17, 22, 10, 3, 0],
      note: 'Squat 4 x 8. Istirahat dua menit antar set.',
    ),
  ];
}
