import '../models/quiz_question.dart';
import '../models/scam_category.dart';

const quizBank = <QuizQuestion>[
  // Banking & OTP
  QuizQuestion(
    id: 'banking-1',
    category: ScamCategory.banking,
    theme: QuizTheme.otp,
    question: 'You get an SMS: "Your bank account is frozen. Reply with the '
        'TAC sent to your phone to unlock it." What should you do?',
    options: [
      'Reply with the TAC so the account is unlocked',
      "Don't reply, and call your bank using its official number",
      'Ask the sender to call you to explain',
    ],
    correctIndex: 1,
    explanation: 'Banks never ask for your TAC or OTP. Anyone who has it can '
        'approve transactions from your account.',
  ),
  QuizQuestion(
    id: 'banking-2',
    category: ScamCategory.banking,
    theme: QuizTheme.otp,
    question: 'A caller from "the bank\'s fraud team" asks for the 6-digit '
        'OTP you just received to "cancel a suspicious transaction". What is '
        'this?',
    options: [
      'A normal security check',
      'A scam: the OTP would approve the transaction',
      'Safe, because the caller knew your full name',
    ],
    correctIndex: 1,
    explanation: 'The OTP is what approves a transaction. Scammers often '
        "already know your name, which doesn't make them genuine.",
  ),
  QuizQuestion(
    id: 'banking-3',
    category: ScamCategory.banking,
    theme: QuizTheme.bankMessage,
    question: 'What is the safest way to log in to your online banking?',
    options: [
      'A link in an SMS saying "Verify your account now"',
      "Typing the bank's official address yourself or using its app",
      'A link shared in a WhatsApp group',
    ],
    correctIndex: 1,
    explanation: 'Links in messages can lead to fake login pages that steal '
        'your username and password.',
  ),
  QuizQuestion(
    id: 'banking-4',
    category: ScamCategory.banking,
    theme: QuizTheme.bankMessage,
    question: 'Someone on WhatsApp sends you an .apk file to "update your '
        'bank security". What should you do?',
    options: [
      'Install it, because banks update security often',
      "Don't install it. It may be malware that steals your OTPs",
      "Install it but don't open it",
    ],
    correctIndex: 1,
    explanation: 'Malicious apps can read your SMS, including OTPs. Only '
        'install apps from the official Play Store or App Store.',
  ),
  QuizQuestion(
    id: 'banking-5',
    category: ScamCategory.banking,
    theme: QuizTheme.bankMessage,
    question: 'Which of these is a warning sign of a banking scam?',
    options: [
      'A message saying log in within 24 hours or your account closes',
      'A monthly statement inside your official banking app',
      'A notification for a purchase you made yourself',
    ],
    correctIndex: 0,
    explanation: 'Short deadlines and threats are pressure tactics to make you '
        'act before you check.',
  ),

  // Lottery & Prize
  QuizQuestion(
    id: 'lottery-1',
    category: ScamCategory.lottery,
    theme: QuizTheme.prize,
    question: 'You receive a message claiming you won RM 5,000 and must pay '
        'RM 50 to claim. What should you do?',
    options: [
      'Pay quickly to claim the prize',
      'Ignore and report as scam',
      'Forward to friends to share the opportunity',
    ],
    correctIndex: 1,
    explanation: 'Never share banking details or send payment for prizes. '
        "Legitimate prizes don't require upfront payment.",
  ),
  QuizQuestion(
    id: 'lottery-2',
    category: ScamCategory.lottery,
    theme: QuizTheme.prize,
    question: 'A message says you won an iPhone in a lucky draw you never '
        'entered. To claim it, send your IC number and bank details. What is '
        'the biggest red flag?',
    options: [
      'The prize is an expensive phone',
      'You never entered, and they want your personal details',
      'The message arrived in the evening',
    ],
    correctIndex: 1,
    explanation: "If you didn't enter, you can't win. Your IC and bank details "
        'can be used for identity theft.',
  ),
  QuizQuestion(
    id: 'lottery-3',
    category: ScamCategory.lottery,
    theme: QuizTheme.prize,
    question: 'A "prize" message asks for a RM30 delivery fee for your gift. '
        "What's the best response?",
    options: [
      'Pay, because RM30 is small compared to the prize',
      "Don't pay. Block and report the sender",
      'Ask them to take the fee out of the prize',
    ],
    correctIndex: 1,
    explanation: 'Small fees are how these scams start. Once you pay, there '
        'will be another "tax" or "charge".',
  ),
  QuizQuestion(
    id: 'lottery-4',
    category: ScamCategory.lottery,
    theme: QuizTheme.prize,
    question: 'Which message is most likely a scam?',
    options: [
      '"TAHNIAH! Anda menang RM10,000! Bayar yuran RM100 untuk tuntut '
          'hadiah."',
      '"Your order has been shipped. Track it in the shop\'s official app."',
      '"Reminder: your library book is due tomorrow."',
    ],
    correctIndex: 0,
    explanation: 'It promises a big prize and asks for an upfront fee: two '
        'classic scam signs.',
  ),
  QuizQuestion(
    id: 'lottery-5',
    category: ScamCategory.lottery,
    theme: QuizTheme.urgency,
    question: 'Why do prize scammers often say the prize "expires today"?',
    options: [
      'To make you act before you think or check',
      'Because real prizes expire very quickly',
      'To help you plan your day',
    ],
    correctIndex: 0,
    explanation: 'Urgency stops you from asking someone or checking the '
        'company. Slow down: real offers can wait.',
  ),

  // Job offers
  QuizQuestion(
    id: 'job-1',
    category: ScamCategory.job,
    theme: QuizTheme.job,
    question: 'A stranger offers you RM500 a day to "like" YouTube videos, but '
        'you must first pay RM100 to register. What is this?',
    options: [
      'A good part-time job for students',
      "A job scam. Real jobs don't make you pay to work",
      'Normal, because all jobs have registration fees',
    ],
    correctIndex: 1,
    explanation: 'Real employers pay you. They never ask you to pay to start '
        'working.',
  ),
  QuizQuestion(
    id: 'job-2',
    category: ScamCategory.job,
    theme: QuizTheme.job,
    question: 'An "employer" wants to use your bank account to receive '
        'payments, and you keep 10%. What could happen?',
    options: [
      'Nothing, it is easy money',
      'You become a money mule and can be investigated by police',
      'Your bank will give you a bonus',
    ],
    correctIndex: 1,
    explanation: 'Accounts used to move scam money are traced by PDRM and '
        'listed on Semak Mule. The account owner can face legal action.',
  ),
  QuizQuestion(
    id: 'job-3',
    category: ScamCategory.job,
    theme: QuizTheme.job,
    question: 'What is the safest way to check a job offer you got on '
        'WhatsApp?',
    options: [
      'Ask the recruiter for more screenshots of salaries',
      'Check the company through official sources and trusted job portals',
      'Trust it if the recruiter replies quickly',
    ],
    correctIndex: 1,
    explanation: "Screenshots are easy to fake. Check the company's "
        'registration (e.g. SSM) and apply through official channels.',
  ),
  QuizQuestion(
    id: 'job-4',
    category: ScamCategory.job,
    theme: QuizTheme.job,
    question: 'After a few "tasks" with small payouts, you are told to deposit '
        'RM1,000 to unlock higher-paying tasks. What should you do?',
    options: [
      "Deposit, because you've been paid before",
      'Stop now. This is a classic task scam',
      'Deposit a smaller amount first',
    ],
    correctIndex: 1,
    explanation: 'Small early payouts are bait to build trust before they ask '
        "for bigger deposits you won't get back.",
  ),
  QuizQuestion(
    id: 'job-5',
    category: ScamCategory.job,
    theme: QuizTheme.job,
    question: 'Which detail in a job advert is a red flag?',
    options: [
      'A clear job description and company address',
      '"No experience needed, earn RM300 per day, contact on Telegram only"',
      'An interview at the company office',
    ],
    correctIndex: 1,
    explanation: 'High pay for no experience, with contact only through '
        'private chat, is typical of job scams.',
  ),

  // Investments
  QuizQuestion(
    id: 'investment-1',
    category: ScamCategory.investment,
    question: 'A Telegram group promises "guaranteed 30% profit every week" '
        'from crypto trading. What is the biggest red flag?',
    options: [
      'The group has many members',
      'The guaranteed high profit. No real investment can promise that',
      'The admin replies politely',
    ],
    correctIndex: 1,
    explanation: 'All real investments carry risk. "Guaranteed" high returns '
        'are a classic sign of fraud.',
  ),
  QuizQuestion(
    id: 'investment-2',
    category: ScamCategory.investment,
    question: 'Before investing with a company, what should you check?',
    options: [
      'Whether it is licensed by the Securities Commission or Bank Negara',
      'How many followers it has on social media',
      'Whether a celebrity promotes it',
    ],
    correctIndex: 0,
    explanation: 'Followers and celebrity ads can be faked. Check the SC '
        'Investor Alert List and BNM Financial Consumer Alert list.',
  ),
  QuizQuestion(
    id: 'investment-3',
    category: ScamCategory.investment,
    question: 'An online friend you met recently shows you big profits from an '
        'investment app and encourages you to join. What should you do?',
    options: [
      "Join quickly so you don't miss out",
      'Be very careful. This is a common romance-investment scam',
      'Invest a small amount to test it first',
    ],
    correctIndex: 1,
    explanation: 'Scammers build trust over weeks and show fake profits. They '
        'even let small "test" withdrawals through so you invest more.',
  ),
  QuizQuestion(
    id: 'investment-4',
    category: ScamCategory.investment,
    question: 'You invested RM500 and the platform shows RM2,000 "profit", but '
        'asks for a RM300 "tax" before you can withdraw. What is happening?',
    options: [
      'A normal tax procedure',
      "A scam. The profit is fake and they'll keep asking for fees",
      'A temporary bank error',
    ],
    correctIndex: 1,
    explanation: 'Fake platforms show made-up profits, then invent fees so you '
        'keep paying. You will not be able to withdraw.',
  ),
  QuizQuestion(
    id: 'investment-5',
    category: ScamCategory.investment,
    question: 'Which statement is TRUE?',
    options: [
      'High returns with no risk are possible if you join early',
      'Higher potential returns usually come with higher risk',
      'Investments shared by friends are always safe',
    ],
    correctIndex: 1,
    explanation: 'Risk and return go together. Anyone promising high returns '
        'with no risk is not telling the truth.',
  ),

  // Parcel & Macau
  QuizQuestion(
    id: 'authority-1',
    category: ScamCategory.authority,
    question: 'A caller says he is a police officer and your bank account is '
        'linked to money laundering. He tells you to move your savings to a '
        '"safe account". What should you do?',
    options: [
      'Transfer the money to protect it',
      'Hang up and call the police or your bank on official numbers',
      'Give him your account number so he can check',
    ],
    correctIndex: 1,
    explanation: 'There is no "safe account". PDRM and Bank Negara will never '
        'ask you to move money.',
  ),
  QuizQuestion(
    id: 'authority-2',
    category: ScamCategory.authority,
    theme: QuizTheme.parcel,
    question: 'A recorded call says a parcel under your name contains illegal '
        'items and asks you to "press 1" to speak to an officer. What is '
        'this?',
    options: [
      'A real courier notification',
      'A common Macau scam opening',
      'A delivery confirmation',
    ],
    correctIndex: 1,
    explanation: 'Fake parcel calls are a common way Macau scams start. Hang '
        'up and contact the courier yourself if you are worried.',
  ),
  QuizQuestion(
    id: 'authority-3',
    category: ScamCategory.authority,
    question: 'The "officer" tells you not to tell anyone about the '
        'investigation. Why?',
    options: [
      "Because it's a real secret investigation",
      'Scammers want to stop family or friends from warning you',
      'To protect your privacy',
    ],
    correctIndex: 1,
    explanation: 'Secrecy is a major red flag. Talk to someone you trust '
        'before you act.',
  ),
  QuizQuestion(
    id: 'authority-4',
    category: ScamCategory.authority,
    theme: QuizTheme.reporting,
    question: "You've already transferred money to a scammer. What should you "
        'do first?',
    options: [
      'Wait a few days to see if they return it',
      'Call the National Scam Response Centre (997) and your bank now',
      'Post about it on social media first',
    ],
    correctIndex: 1,
    explanation: 'Acting fast gives the best chance of freezing the money. '
        'Then make a police report.',
  ),
  QuizQuestion(
    id: 'authority-5',
    category: ScamCategory.authority,
    theme: QuizTheme.urgency,
    question: 'A caller claiming to be from LHDN says you owe tax and will be '
        'arrested today unless you pay now through a link. What is the '
        'biggest red flag?',
    options: [
      'The threat of arrest today and payment through a link',
      'The caller knows your name',
      'The call came on a weekday',
    ],
    correctIndex: 0,
    explanation: 'Government agencies do not threaten instant arrest or '
        'collect payment through links in calls or messages.',
  ),

  // Charity
  QuizQuestion(
    id: 'charity-1',
    category: ScamCategory.charity,
    question: 'After a flood, a WhatsApp message asks for donations to a '
        'personal bank account. What should you do?',
    options: [
      'Donate quickly, because people need help',
      "Donate through a registered organisation's official channels",
      'Forward the message to all your groups',
    ],
    correctIndex: 1,
    explanation: 'Scammers take advantage of disasters. Registered charities '
        "accept donations through their own accounts, not someone's personal "
        'one.',
  ),
  QuizQuestion(
    id: 'charity-2',
    category: ScamCategory.charity,
    question: 'Which is a sign that a charity request might be fake?',
    options: [
      'It has an official website and registration number',
      "It pressures you to donate now to an individual's account",
      'It publishes reports on how donations are used',
    ],
    correctIndex: 1,
    explanation: 'Pressure to give immediately, to a personal account, is a '
        'warning sign.',
  ),
  QuizQuestion(
    id: 'charity-3',
    category: ScamCategory.charity,
    question: 'Someone calls asking for a donation and wants your card details '
        'over the phone. What should you do?',
    options: [
      'Give your card details',
      "Decline, and donate on the charity's official website if you wish",
      'Give only the card number, not the CVV',
    ],
    correctIndex: 1,
    explanation: 'Never give card details to unexpected callers. Choose how '
        'and where you donate yourself.',
  ),
  QuizQuestion(
    id: 'charity-4',
    category: ScamCategory.charity,
    question: 'Why do fake charity messages often ask you to share them '
        'widely?',
    options: [
      'To reach more victims quickly',
      'Because real charities never use social media',
      'To make them look less trustworthy',
    ],
    correctIndex: 0,
    explanation: 'Every share reaches new potential victims, and a message '
        'from a friend feels more trustworthy.',
  ),

  // General
  QuizQuestion(
    id: 'general-1',
    category: null,
    theme: QuizTheme.otp,
    question: 'Which of these should you NEVER share with anyone?',
    options: [
      'Your OTP, PIN or password',
      'Your favourite food',
      'The name of your university',
    ],
    correctIndex: 0,
    explanation: 'Your OTP, PIN and password protect your accounts. No real '
        'bank, company or agency will ask for them.',
  ),
  QuizQuestion(
    id: 'general-2',
    category: null,
    theme: QuizTheme.reporting,
    question: "What is PDRM's Semak Mule portal used for?",
    options: [
      'Checking if a phone number or bank account is linked to scams',
      'Paying traffic summonses',
      'Applying for a passport',
    ],
    correctIndex: 0,
    explanation: 'Semak Mule (semakmule.rmp.gov.my) lets you check phone '
        'numbers and bank accounts reported to the police.',
  ),
  QuizQuestion(
    id: 'general-3',
    category: null,
    theme: QuizTheme.shortLink,
    question: 'An unknown number sends "Is this you in the photo? bit.ly/..." '
        "What's the safest thing to do?",
    options: [
      'Open the link to see the photo',
      "Don't open it. If you know the sender, ask them another way",
      'Forward it to friends to check',
    ],
    correctIndex: 1,
    explanation: 'Curiosity links often lead to fake login pages or malware. '
        'Short links hide where they really go.',
  ),
  QuizQuestion(
    id: 'general-4',
    category: null,
    theme: QuizTheme.urgency,
    question: 'What trick do scam messages commonly use?',
    options: [
      'Creating urgency or fear so you act without thinking',
      'Giving you plenty of time to decide',
      'Telling you to verify through official channels',
    ],
    correctIndex: 0,
    explanation: 'Urgency, fear, authority and rewards are the main tools of '
        'social engineering.',
  ),

  // Added for the eight-topic general quiz.
  QuizQuestion(
    id: 'parcel-1',
    category: ScamCategory.authority,
    theme: QuizTheme.parcel,
    question: 'An SMS says: "Your parcel cannot be delivered. Pay RM1.99 to '
        'update your address: bit.ly/..." What is this?',
    options: [
      'A normal courier fee',
      "A fake delivery scam. Check tracking in the courier's official app",
      'A message from customs',
    ],
    correctIndex: 1,
    explanation: 'Fake delivery messages use small fees and links to steal '
        'card details. Couriers do not ask for payment through SMS links.',
  ),
  QuizQuestion(
    id: 'shortlink-2',
    category: null,
    theme: QuizTheme.shortLink,
    question: 'An SMS from "your bank" contains a link like tinyurl.com/... '
        'Why is this risky?',
    options: [
      'Short links hide the real website, which could be a fake login page',
      'Short links are always safe because they are shorter',
      'Banks always use short links in SMS',
    ],
    correctIndex: 0,
    explanation: 'You cannot see where a short link goes before opening it. '
        'Open your bank\'s official app instead.',
  ),
  QuizQuestion(
    id: 'reporting-1',
    category: null,
    theme: QuizTheme.reporting,
    question: 'When should you submit a scam report in this app?',
    options: [
      'Whenever you get a message from a number you do not know',
      'Only when there is suspicious behaviour, such as unsafe links, payment '
          'or OTP requests, or impersonation',
      'To get back at someone you argued with',
    ],
    correctIndex: 1,
    explanation: 'False reports make the database less reliable. Report only '
        'messages that show real scam behaviour.',
  ),
  QuizQuestion(
    id: 'reporting-2',
    category: null,
    theme: QuizTheme.reporting,
    question: "You're unsure whether an SMS from your bank's short code is "
        'real. What is the most responsible thing to do?',
    options: [
      'Report it as a confirmed scam straight away',
      "Check with the bank through its official app or hotline, and request "
          'a manual review if needed',
      'Forward it to all your friends as a warning',
    ],
    correctIndex: 1,
    explanation: 'Messages from official senders are reviewed manually '
        'instead of being counted as scams straight away.',
  ),
];
