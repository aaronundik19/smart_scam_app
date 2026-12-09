import '../models/scam_category.dart';

/// Content for one scam topic in the Awareness and Learning Module.
class Lesson {
  const Lesson({
    required this.summary,
    required this.remember,
    required this.example,
    this.exampleTranslation,
    required this.warningSigns,
    required this.dos,
    required this.donts,
  });

  final String summary;
  final String remember;

  /// A realistic example message (links are defanged with "[.]").
  final String example;

  /// English translation when [example] is in Malay.
  final String? exampleTranslation;
  final List<String> warningSigns;
  final List<String> dos;
  final List<String> donts;
}

const lessons = <ScamCategory, Lesson>{
  ScamCategory.banking: Lesson(
    summary: 'Scammers impersonate banks asking for OTP codes. They create '
        'urgency by claiming your account is compromised or locked.',
    remember: 'Real banks will NEVER ask for your OTP, PIN, or password via '
        'SMS, call, or email.',
    example: 'BANK ALERT: Akaun anda telah disekat sementara kerana aktiviti '
        'luar biasa. Sila sahkan identiti anda dalam masa 24 jam di '
        'http://secure-bank-login[.]com',
    exampleTranslation: 'Your account has been temporarily blocked due to '
        'unusual activity. Please verify your identity within 24 hours at '
        'the link.',
    warningSigns: [
      'Asks for your OTP, TAC, PIN or password',
      'Says your account is blocked, frozen or "compromised"',
      'Gives you a link to "verify" or log in',
      'Gives you a very short deadline, e.g. 24 hours',
    ],
    dos: [
      'Call your bank using the number on the back of your card',
      'Type the bank website address yourself or use the official app',
      'Check your account in the official app if you are worried',
    ],
    donts: [
      'Never share OTP, TAC, PIN or passwords, even with "bank staff"',
      "Don't log in through links sent by SMS or WhatsApp",
      "Don't install apps (.apk files) sent to you in chats",
    ],
  ),
  ScamCategory.lottery: Lesson(
    summary: 'Scammers say you have won a prize, lucky draw or cash reward, '
        'then ask you to pay a "processing fee", "tax" or "delivery charge" '
        'before you can claim it.',
    remember: "Legitimate prizes don't require upfront payment. If you never "
        "entered a contest, you can't win it.",
    example: 'TAHNIAH! Anda telah memenangi RM5,000 dalam Cabutan Bertuah. '
        'Bayar yuran pemprosesan RM50 untuk menuntut hadiah anda hari ini!',
    exampleTranslation: 'CONGRATULATIONS! You have won RM5,000 in a Lucky '
        'Draw. Pay a RM50 processing fee to claim your prize today!',
    warningSigns: [
      'You "won" a contest you never joined',
      'You must pay a fee, tax or delivery charge first',
      'Asks for your IC or bank details to "send" the prize',
      'Pressure to claim before the prize "expires"',
    ],
    dos: [
      "Check the promotion on the company's official website or page",
      'Ask yourself: did I actually enter this contest?',
      'Block the sender and report the message',
    ],
    donts: [
      "Don't pay any fee to receive a prize",
      "Don't share your IC, bank or card details",
      "Don't forward prize messages to friends",
    ],
  ),
  ScamCategory.job: Lesson(
    summary: 'Fake job offers promise easy money for simple tasks like liking '
        'videos or reviewing products. After a few small payouts, you are '
        'asked to "deposit" money to unlock bigger tasks, or to let them use '
        'your bank account.',
    remember: 'A real job never asks you to pay to work. Letting someone use '
        'your bank account makes you a money mule, and that is a crime.',
    example: 'Hi! We are hiring part-time staff. Just like YouTube videos and '
        'earn RM300-RM800 per day. No experience needed. Contact our HR on '
        'Telegram: t[.]me/hr_kerja_online',
    warningSigns: [
      'Very high pay for very easy work',
      'They contact you first, often on WhatsApp or Telegram',
      'You must pay a deposit or "registration fee"',
      'They ask to "rent" or use your bank account',
    ],
    dos: [
      'Check the company is registered (e.g. SSM) and has a real office',
      "Apply through trusted job portals or the company's official site",
      "Ask your university's career centre if you are unsure",
    ],
    donts: [
      "Don't pay any fee to get a job",
      'Never let anyone use your bank account or e-wallet',
      "Don't send your IC or bank card to online \"employers\"",
    ],
  ),
  ScamCategory.investment: Lesson(
    summary: 'Investment scams promise guaranteed, very high returns, often '
        'in crypto, forex or "exclusive" schemes promoted in Telegram groups, '
        'fake celebrity ads, or by an online "friend" who slowly gains your '
        'trust.',
    remember: 'Nobody can guarantee profit. Check the Securities Commission '
        'Malaysia Investor Alert List before investing.',
    example: 'Join our VIP investment group! Guaranteed 30% profit every week '
        'with our crypto trading robot. Limited slots, invest RM500 today '
        'and withdraw anytime!',
    warningSigns: [
      '"Guaranteed" profit or very high returns in a short time',
      'Pressure to invest quickly because of "limited slots"',
      "Promoted by celebrities, \"mentors\" or online friends you've never met",
      'Money goes to a personal account or crypto wallet',
    ],
    dos: [
      'Check the company is licensed by the SC or Bank Negara Malaysia',
      'Search the SC Investor Alert List and BNM Financial Consumer Alert',
      'Talk to family or someone you trust before investing',
    ],
    donts: [
      "Don't trust screenshots of other people's \"profits\"",
      "Don't invest money you can't afford to lose",
      "Don't pay extra \"tax\" or fees to withdraw your money",
    ],
  ),
  ScamCategory.authority: Lesson(
    summary: 'In a Macau scam, someone pretending to be a courier, the police '
        '(PDRM), Bank Negara or LHDN says you are linked to a crime or owe '
        'money. The call is "transferred" to a fake officer who pressures you '
        'to move money into a "safe account".',
    remember: 'PDRM, Bank Negara Malaysia and LHDN will never ask you to '
        'transfer money over the phone or keep a case secret.',
    example: 'Bungkusan atas nama anda mengandungi barang terlarang dan telah '
        'ditahan oleh pihak kastam. Kes anda telah dirujuk kepada polis. '
        'Tekan 1 untuk bercakap dengan pegawai.',
    exampleTranslation: 'A parcel under your name contains prohibited items '
        'and has been held by customs. Your case has been referred to the '
        'police. Press 1 to speak to an officer.',
    warningSigns: [
      'Says you are linked to a crime, unpaid tax or an illegal parcel',
      'Your call is "transferred" between departments or officers',
      'Threatens arrest, a warrant or a frozen account',
      'Tells you to keep it secret and move money to a "safe account"',
    ],
    dos: [
      "Hang up and call the agency's official number yourself",
      'Tell a family member or friend; scammers rely on secrecy',
      'Call the National Scam Response Centre (997) if you have paid',
    ],
    donts: [
      "Never transfer money to a \"safe account\". It doesn't exist",
      "Don't give banking details or your IC number over the phone",
      "Don't install apps or screen-sharing tools a caller asks for",
    ],
  ),
  ScamCategory.charity: Lesson(
    summary: 'Fake charity appeals use emotional stories (floods, sick '
        'children or disaster victims) to ask for urgent donations, often to '
        'a personal bank account.',
    remember: 'Real charities are registered and accept donations through '
        'official channels. Take a moment to verify before you give.',
    example: 'URGENT!!! Flood victims need your help NOW. Donate any amount to '
        'account 1234567890 (Pn Aisyah). Please share with everyone!',
    warningSigns: [
      'A very emotional story with pressure to donate now',
      'Money goes to a personal account, not an organisation',
      'No official website or registration details',
      'Asks you to forward the message to everyone',
    ],
    dos: [
      'Donate through well-known, registered organisations',
      "Check the charity's official website or social media pages",
      'Make sure the account name belongs to the organisation',
    ],
    donts: [
      "Don't transfer \"charity\" money to personal accounts",
      "Don't share donation messages before checking them",
      "Don't give card details to callers asking for donations",
    ],
  ),
};

/// General tips (prototype "Safety Tips" screen).
const generalDos = [
  'Verify sender identity through official channels',
  'Check for spelling and grammar errors',
  'Contact your bank directly if unsure',
];

const generalDonts = [
  'Never share OTP, PIN, or passwords',
  "Don't click suspicious links",
  "Don't respond to urgent payment requests",
];

/// Shown when a scanned message has no warning signs (the "No" branch of the
/// system flow diagram).
const safeCommunicationAdvice = [
  'Even messages from people you know can be fake. Their accounts can be '
      'hacked, so verify any request for money by calling them.',
  'Only open links you were expecting, and check the website address '
      'carefully.',
  'If something feels wrong, ask someone you trust before you act.',
];

/// Rotated daily on the home screen.
const tipsOfTheDay = [
  'Banks will never ask for your OTP or TAC. Not by SMS, call or WhatsApp.',
  'Lost money to a scam? Call the National Scam Response Centre at 997 '
      'immediately.',
  "If you didn't enter a lucky draw, you can't win it.",
  'Check phone numbers and bank accounts on PDRM Semak Mule before you pay.',
  'Never let anyone "rent" your bank account. It makes you a money mule.',
  'No real investment can guarantee profit.',
  'Police and Bank Negara will never ask you to move money to a "safe '
      'account".',
  'Only install apps from the Play Store or App Store, never from chat '
      'links.',
];

/// Examples (sender, message) for the "Try an example" button on the
/// message detector. An empty sender means "not provided".
const sampleMessages = <(String, String)>[
  (
    '+60 11-2345 6789',
    'MAYBANK: Your account has been suspended due to unusual activity. '
        'Verify within 24 hours at http://secure-bank-login[.]com and enter '
        'your TAC.',
  ),
  (
    '66628',
    'BANK: RM250.00 was debited from your account ending 1234 on 21/10. If '
        'this was not you, call the number on the back of your card.',
  ),
  (
    '',
    'TAHNIAH! Anda telah memenangi RM5,000 dalam Cabutan Bertuah. Bayar '
        'yuran pemprosesan RM50 untuk menuntut hadiah anda!',
  ),
  (
    '',
    'Hi! We are hiring part-time staff. Just like YouTube videos and earn '
        'RM300 per day. No experience needed. Contact our HR on Telegram now.',
  ),
  (
    '80000 MAXIS',
    'Your bill of RM88.00 is due on 25/10. Pay via the Maxis app to avoid '
        'barring.',
  ),
  (
    '',
    'Hi Mum, this is my new number. My phone broke. Can you help me transfer '
        'RM300 to my friend urgently?',
  ),
  (
    '',
    'Ini pegawai bank. Akaun anda dibekukan kerana disyaki terlibat dalam '
        'pengubahan wang haram. Muat turun aplikasi AnyDesk untuk pengesahan '
        'segera.',
  ),
  (
    '',
    'Hi, the FYP meeting has moved to 3pm tomorrow at Block B. See you there!',
  ),
];
