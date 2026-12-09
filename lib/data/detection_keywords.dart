/// "KEYWORD AND PATTERN DATABASE" from the detection pseudocode.
///
/// Each list starts with the words from the pseudocode, followed by Malay
/// equivalents and common variants kept from version 2.
class DetectionKeywords {
  static const urgency = [
    // Pseudocode
    'urgent', 'immediately', 'act now', 'final notice', 'within 24 hours',
    'avoid interruption', 'avoid barring', 'verify now', 'sahkan',
    'tindakan segera',
    // Kept from version 2
    'urgently', 'asap', 'right now', 'last chance', 'expires today',
    'limited slots', 'segera', 'dengan segera', 'sekarang juga',
    'dalam masa 24 jam', 'notis akhir', 'tamat tempoh', 'peluang terakhir',
  ];

  static const authority = [
    // Pseudocode
    'bank', 'maybank', 'cimb', 'bank islam', 'lhdn', 'kwsp', 'epf', 'police',
    'pdrm', 'jpj', 'digi', 'celcom', 'celcomdigi', 'maxis', 'hotlink',
    'shopee', 'courier', 'customs', 'gd express',
    // Kept from version 2
    'public bank', 'rhb', 'hong leong', 'ambank', 'bsn', 'bank negara', 'bnm',
    'polis', 'kastam', 'mahkamah', 'court', 'umobile', 'unifi',
    'pos malaysia', 'poslaju', 'tng', 'touch n go', "touch 'n go", 'ewallet',
    'e-wallet', 'grabpay', 'shopeepay',
  ];

  static const financial = [
    // Pseudocode
    'refund', 'prize', 'winner', 'investment', 'profit', 'return', 'payment',
    'pay', 'rm', 'amount', 'topup', 'top up', 'rebate', 'transfer',
    // Kept from version 2
    'deposit', 'fee', 'tax', 'salary', 'commission', 'donate', 'bayar',
    'bayaran', 'yuran', 'caj', 'cukai', 'hadiah', 'menang', 'pulangan',
    'keuntungan', 'pindahkan', 'gaji', 'komisen', 'derma', 'sumbangan',
  ];

  static const personalInfo = [
    // Pseudocode
    'otp', 'password', 'pin', 'ic number', 'credit card', 'banking details',
    'verify your details', 'update your address', 'sahkan maklumat',
    'sahkan alamat',
    // Kept from version 2
    'tac', 'cvv', 'verification code', 'card number', 'card details',
    'bank details', 'account number', 'mykad', 'kata laluan',
    'kod pengesahan', 'nombor ic', 'kad pengenalan', 'nombor akaun',
    'butiran bank',
  ];

  /// Link indicators. Web addresses without these (e.g. "example.com") are
  /// also found by the URL check in the detector.
  static const link = [
    // Pseudocode
    'http://', 'https://', 'bit.ly', 'tinyurl', 'www.',
    // Kept from version 2
    't.me/', 'wa.me/', 'chat.whatsapp.com', '.apk', 'cutt.ly', 'rb.gy',
    's.id/', 'shorturl.at', 'is.gd',
  ];

  static const investment = [
    // Pseudocode
    'investment', 'invest', 'trading', 'crypto', 'bitcoin', 'btc', 'stock',
    'gold', 'high return', 'guaranteed profit', 'trading signals',
    // Kept from version 2
    'forex', 'usdt', 'guaranteed return', 'passive income', 'pelaburan',
    'melabur', 'kripto', 'pulangan dijamin',
  ];

  static const parcel = [
    // Pseudocode
    'parcel', 'shipment', 'delivery', 'redeliver', 'address', 'courier',
    'tracking', 'customs',
    // Kept from version 2
    'bungkusan', 'penghantaran', 'kurier', 'alamat', 'kastam', 'poslaju',
  ];

  static const job = [
    // Pseudocode
    'job', 'part time', 'salary', 'commission', 'registration fee',
    'work from home', 'earn rm',
    // Kept from version 2
    'part-time', 'no experience', 'daily salary', 'daily income',
    'like videos', 'simple task', 'online task', 'kerja sambilan',
    'kerja dari rumah', 'tiada pengalaman', 'tanpa pengalaman',
    'gaji harian', 'tugasan mudah',
  ];

  static const prize = [
    // Pseudocode
    'prize', 'winner', 'reward', 'claim', 'congratulations', 'lucky draw',
    // Kept from version 2
    'you won', 'you have won', 'tahniah', 'menang', 'memenangi', 'hadiah',
    'cabutan bertuah', 'ganjaran',
  ];

  /// Kept from version 2: threats and legal pressure (Macau scams,
  /// account-blocking scams).
  static const threat = [
    'arrest', 'arrested', 'warrant', 'legal action', 'summons', 'court case',
    'money laundering', 'blocked', 'suspended', 'frozen', 'locked',
    'deactivated', 'terminated', 'blacklisted', 'safe account', 'press 1',
    'your case', 'do not tell anyone', "don't tell anyone", 'tangkap',
    'ditangkap', 'waran', 'saman', 'tindakan undang-undang',
    'pengubahan wang haram', 'dibekukan', 'disekat', 'digantung',
    'ditamatkan', 'senarai hitam', 'akaun selamat', 'tekan 1', 'kes anda',
    'jangan beritahu',
  ];

  /// Kept from version 2: someone pretending to be family or a friend with a
  /// new number ("Hi Mum, this is my new number").
  static const familyImpersonation = [
    'new number', 'changed my number', 'lost my phone', 'phone broke',
    'phone is broken', 'phone is spoilt', 'can you help me', 'lend me',
    'send me money', 'transfer to my friend', 'nombor baru', 'tukar nombor',
    'phone rosak', 'hp rosak', 'fon rosak', 'telefon rosak', 'hilang telefon',
    'boleh tolong', 'pinjam duit', 'pinjamkan',
  ];

  /// Kept from version 2: requests to install an app or give remote access.
  static const appInstall = [
    '.apk', 'apk file', 'install apk', 'install this app', 'install the app',
    'download this app', 'download the app', 'anydesk', 'teamviewer',
    'screen sharing', 'share your screen', 'remote access',
    'muat turun aplikasi', 'pasang aplikasi', 'kongsi skrin',
  ];
}

/// Words used by "DETECTED MESSAGE TYPE".
class TypeKeywords {
  static const officialBanking = [
    'transaction', 'account', 'payment', 'card', 'banking', 'transfer',
    'debit', 'credit', 'transaksi', 'akaun', 'bayaran', 'kad',
  ];
  static const officialTelco = [
    'bill', 'amount', 'barring', 'topup', 'top up', 'quota', 'service', 'bil',
    'jumlah', 'kuota', 'perkhidmatan',
  ];
  static const verifiedPaymentConfirmation = [
    'payment received', 'paid', 'receipt', 'bayaran diterima', 'resit',
  ];
  static const verifiedBilling = ['bill', 'amount', 'payment', 'bil', 'jumlah'];
  static const verifiedService = ['quota', 'plan', 'internet', 'kuota', 'pelan'];
  static const verifiedPromotion = [
    'offer', 'rebate', 'promotion', 'tawaran', 'promosi',
  ];
  static const verifiedDelivery = [
    'parcel', 'delivery', 'bungkusan', 'penghantaran',
  ];

  static const otpScam = [
    'otp', 'password', 'pin', 'tac', 'kata laluan', 'account suspended',
    'suspended', 'dibekukan', 'disekat',
  ];
  static const investmentScam = [
    'investment', 'crypto', 'trading', 'profit', 'pelaburan', 'kripto',
    'forex', 'keuntungan',
  ];
  static const parcelScam = [
    'parcel', 'shipment', 'delivery', 'address', 'bungkusan', 'penghantaran',
    'alamat',
  ];
  static const jobScam = [
    'job', 'part time', 'part-time', 'salary', 'registration fee', 'kerja',
    'gaji', 'komisen', 'hiring',
  ];
  static const prizeScam = [
    'prize', 'winner', 'reward', 'lucky draw', 'you won', 'hadiah', 'menang',
    'ganjaran', 'cabutan bertuah', 'tahniah',
  ];
  static const charityScam = [
    'donate', 'donation', 'charity', 'flood victims', 'derma', 'sumbangan',
    'mangsa banjir', 'tabung',
  ];
  static const financialOrBilling = [
    'payment', 'pay', 'bill', 'billing', 'amount', 'topup', 'top up', 'bayar',
    'bayaran', 'bil', 'jumlah',
  ];
}

/// Verbs that turn a mention of personal details into a request for them,
/// e.g. "reply with your OTP" as opposed to "do not share your OTP".
const requestPhrases = [
  'reply', 'send', 'provide', 'give', 'tell us', 'tell me', 'share with',
  'submit', 'key in', 'enter your', 'update your', 'verify your',
  'confirm your', 'fill in', 'berikan', 'hantar', 'balas', 'masukkan',
  'kemaskini', 'isi', 'sahkan maklumat', 'sahkan alamat',
];

/// Words that turn a phone number in a message into a callback request.
const callbackPhrases = [
  'call', 'contact', 'dial', 'ring', 'whatsapp', 'text', 'sms', 'reach',
  'hubungi', 'telefon', 'talian', 'panggil', 'mesej',
];

/// Standard safety advice that appears in genuine OTP messages.
const safetyAdvicePhrases = [
  'do not share', "don't share", 'never share', 'jangan kongsi',
  'jangan dedahkan', 'jangan berikan',
];
