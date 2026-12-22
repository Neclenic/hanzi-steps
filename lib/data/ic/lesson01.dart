import '../integrated_chinese.dart';
import '../textbook.dart' show TbAsk, TbFill, TbOrder;

// Integrated Chinese, Lesson 1: Greetings.

typedef _L = IcLine;
typedef _W = IcWord;

const icLesson01 = IcLesson(
  id: 'ic1-01',
  number: 1,
  title: 'Greetings',
  titleZh: '问好',
  titlePy: 'Wèn hǎo',
  goals: [
    'Say hello and ask someone their name',
    'Give your own family name and full name',
    'Say whether someone is a student or a teacher',
    'Say where someone is from',
  ],
  parts: [
    IcPart(
      title: 'What is your name?',
      scene: 'The first day at university. Lin Yue is giving out name badges.',
      lines: [
        _L('林月', '先生 ， 你 好 ！ 请 问 ， 你 贵 姓 ？', 'xiān sheng nǐ hǎo qǐng wèn nǐ guì xìng',
            'Hello, sir! May I ask your family name?'),
        _L('陈明', '你 好 ！ 我 姓 陈 。', 'nǐ hǎo wǒ xìng chén', 'Hello! My family name is Chen.'),
        _L('林月', '陈 先生 ， 你 叫 什么 名字 ？', 'chén xiān sheng nǐ jiào shén me míng zi', 'Mr Chen, what is your name?'),
        _L('陈明', '我 叫 陈明 。 小姐 ， 你 呢 ？', 'wǒ jiào chén míng xiǎo jiě nǐ ne', "I'm Chen Ming. And you, miss?"),
        _L('林月', '我 姓 林 ， 叫 林月 。', 'wǒ xìng lín jiào lín yuè', "My family name is Lin. I'm Lin Yue."),
        _L('安娜', '你 好 ， 林 小姐 ！ 我 叫 安娜 。', 'nǐ hǎo lín xiǎo jiě wǒ jiào ān nà', "Hello, Miss Lin! I'm Anna."),
      ],
      vocab: [
        _W('你', 'nǐ', 'pr', 'you'),
        _W('好', 'hǎo', 'adj', 'good, well'),
        _W('请', 'qǐng', 'v', 'please; to invite'),
        _W('问', 'wèn', 'v', 'to ask'),
        _W('贵', 'guì', 'adj', 'honourable (in polite questions); expensive'),
        _W('姓', 'xìng', 'v/n', 'to have the family name …; family name'),
        _W('我', 'wǒ', 'pr', 'I, me'),
        _W('呢', 'ne', 'qp', '(and what about …?)'),
        _W('小姐', 'xiǎojiě', 'n', 'Miss; young lady'),
        _W('叫', 'jiào', 'v', 'to be called; to call'),
        _W('什么', 'shénme', 'qpr', 'what'),
        _W('名字', 'míngzi', 'n', 'name'),
        _W('先生', 'xiānsheng', 'n', 'Mr; gentleman; husband'),
        _W('李友', 'Lǐ Yǒu', 'pn', 'Li You, a student in the book', isPerson: true),
        _W('李', 'Lǐ', 'pn/n', 'a family name; plum'),
        _W('王朋', 'Wáng Péng', 'pn', 'Wang Peng, a student in the book', isPerson: true),
        _W('王', 'Wáng', 'pn/n', 'a family name; king'),
      ],
      grammar: [
        IcGrammar(
          1,
          'Family names with 姓',
          'person + 姓 + family name',
          '姓 is a verb: "to have the family name …". A name, or 什么, has to follow it, so 我姓 alone is not a sentence. '
              'The polite question is 你贵姓？ With 贵 you honour the other person, so never use it about yourself.',
          [
            _L('', '你 姓 什么 ？', 'nǐ xìng shén me', 'What is your family name?'),
            _L('', '陈 先生 ， 你 好 ！ 我 姓 林 。', 'chén xiān sheng nǐ hǎo wǒ xìng lín', 'Hello, Mr Chen! My family name is Lin.'),
            _L('', '请 问 ， 先生 贵 姓 ？', 'qǐng wèn xiān sheng guì xìng', 'May I ask your family name, sir?'),
          ],
          mistake: ('我贵姓林。', '我姓林。'),
        ),
        IcGrammar(
          2,
          'Asking back with 呢',
          '…, person + 呢？',
          '呢 turns the question round: "and you?", "what about her?". It only works when it is already clear what you are '
              'talking about, because it stands for the whole question you would otherwise repeat.',
          [
            _L('', '我 叫 安娜 ， 你 呢 ？', 'wǒ jiào ān nà nǐ ne', "I'm Anna. And you?"),
            _L('', '我 姓 陈 。 小姐 呢 ？', 'wǒ xìng chén xiǎo jiě ne', 'My family name is Chen. And yours, miss?'),
            _L('', '小姐 姓 林 。 先生 呢 ？', 'xiǎo jiě xìng lín xiān sheng ne', "The lady's family name is Lin. What about the gentleman?"),
          ],
        ),
        IcGrammar(
          3,
          'Names with 叫',
          'person + 叫 + name',
          '叫 gives the name you go by: your full name, or a given name. A family name on its own goes with 姓 instead. '
              'In a full name the family name comes first: 陈明 is Mr Chen.',
          [
            _L('', '你 叫 什么 名字 ？', 'nǐ jiào shén me míng zi', 'What is your name?'),
            _L('', '我 姓 陈 ， 叫 陈明 。', 'wǒ xìng chén jiào chén míng', 'My family name is Chen. My name is Chen Ming.'),
            _L('', '林 小姐 叫 林月 。', 'lín xiǎo jiě jiào lín yuè', "Miss Lin's full name is Lin Yue."),
          ],
          mistake: ('我叫陈。', '我姓陈。'),
        ),
        IcGrammar(
          4,
          'Word order',
          'subject + verb + object',
          'A simple sentence has the same order as in English. The difference is in questions: nothing moves. The question word '
              'stands exactly where the answer will stand.',
          [
            _L('', '你 姓 什么 ？', 'nǐ xìng shén me', 'What is your family name? (You are named what?)'),
            _L('', '我 姓 陈 。', 'wǒ xìng chén', 'My family name is Chen.'),
            _L('', '陈 先生 叫 什么 名字 ？', 'chén xiān sheng jiào shén me míng zi', "What is Mr Chen's full name?"),
          ],
          mistake: ('什么你姓？', '你姓什么？'),
        ),
      ],
      notes: [
        ('你好', 'Fits any time of day, for people you know and people you don\'t. The answer is simply 你好.'),
        ('请问', 'Literally "please may I ask". Say it before a question to a stranger, like "excuse me".'),
        ('您 nín', 'The polite form of 你, for older people, teachers and customers: 您贵姓？'),
        ('Titles', 'They follow the family name: 陈先生, 林小姐, 陈老师.'),
        ('小姐', 'After a family name it is polite. But calling a stranger just 小姐 can sound rude in mainland China today, '
            'so start with 你好 or 请问 instead. Two third tones meet in it, so the first one rises: say xiáojiě.'),
      ],
    ),
    IcPart(
      title: 'Where are you from?',
      scene: 'After class. Anna is looking for her Chinese teacher.',
      lines: [
        _L('安娜', '请 问 ， 你 是 陈 老师 吗 ？', 'qǐng wèn nǐ shì chén lǎo shī ma', 'Excuse me, are you Teacher Chen?'),
        _L('陈明', '不 ， 我 不 是 老师 。 我 叫 陈明 ， 是 学生 。', 'bù wǒ bú shì lǎo shī wǒ jiào chén míng shì xué sheng',
            "No, I'm not a teacher. I'm Chen Ming, a student."),
        _L('安娜', '我 也 是 学生 ， 我 叫 安娜 。 你 是 中国 人 吗 ？', 'wǒ yě shì xué sheng wǒ jiào ān nà nǐ shì zhōng guó rén ma',
            "I'm a student too. I'm Anna. Are you Chinese?"),
        _L('陈明', '是 。 安娜 ， 你 是 美国 人 吗 ？', 'shì ān nà nǐ shì měi guó rén ma', 'Yes. Anna, are you American?'),
        _L('安娜', '是 ， 我 是 纽约 人 。 陈明 ， 你 是 北京 人 吗 ？', 'shì wǒ shì niǔ yuē rén chén míng nǐ shì běi jīng rén ma',
            "Yes, I'm from New York. Chen Ming, are you from Beijing?"),
        _L('陈明', '不 是 。 林月 是 北京 人 ， 陈 老师 也 是 北京 人 。',
            'bú shì lín yuè shì běi jīng rén chén lǎo shī yě shì běi jīng rén', 'No. Lin Yue is from Beijing, and so is Teacher Chen.'),
        _L('安娜', '陈 老师 叫 什么 名字 ？', 'chén lǎo shī jiào shén me míng zi', "What is Teacher Chen's full name?"),
        _L('陈明', '请 问 林月 ！', 'qǐng wèn lín yuè', 'Please ask Lin Yue!'),
      ],
      vocab: [
        _W('是', 'shì', 'v', 'to be'),
        _W('老师', 'lǎoshī', 'n', 'teacher'),
        _W('吗', 'ma', 'qp', '(makes a yes-or-no question)'),
        _W('不', 'bù', 'adv', 'not, no'),
        _W('学生', 'xuésheng', 'n', 'student'),
        _W('也', 'yě', 'adv', 'also, too'),
        _W('人', 'rén', 'n', 'person, people'),
        _W('中国', 'Zhōngguó', 'pn', 'China'),
        _W('北京', 'Běijīng', 'pn', 'Beijing'),
        _W('美国', 'Měiguó', 'pn', 'the United States'),
        _W('纽约', 'Niǔyuē', 'pn', 'New York'),
      ],
      grammar: [
        IcGrammar(
          5,
          'Saying what someone is: 是',
          'A + 是 + B',
          '是 puts an equals sign between two nouns: 林月 = 学生. It never changes its form, whoever you talk about. Don\'t use it '
              'before a describing word such as "tall" or "good".',
          [
            _L('', '林月 是 学生 。', 'lín yuè shì xué sheng', 'Lin Yue is a student.'),
            _L('', '陈 老师 是 中国 人 。', 'chén lǎo shī shì zhōng guó rén', 'Teacher Chen is Chinese.'),
            _L('', '我 是 学生 ， 你 是 老师 。', 'wǒ shì xué sheng nǐ shì lǎo shī', "I'm a student, you're a teacher."),
          ],
        ),
        IcGrammar(
          6,
          'Yes-or-no questions with 吗',
          'statement + 吗？',
          'Say the statement and add 吗; the order stays the same. To answer, repeat the verb: 是 for yes, 不是 for no. A question '
              'that already has 什么 doesn\'t take 吗.',
          [
            _L('', '你 是 学生 吗 ？', 'nǐ shì xué sheng ma', 'Are you a student?'),
            _L('', '安娜 是 纽约 人 吗 ？', 'ān nà shì niǔ yuē rén ma', 'Is Anna from New York?'),
            _L('', '你 姓 陈 吗 ？', 'nǐ xìng chén ma', 'Is your family name Chen?'),
          ],
          mistake: ('你叫什么名字吗？', '你叫什么名字？'),
        ),
        IcGrammar(
          7,
          'Saying no with 不',
          '不 + verb',
          '不 goes right before the verb. It is bù on its own, but changes to bú before another fourth tone, so you say '
              'bú shì, bú xìng and bú jiào.',
          [
            _L('', '我 不 是 老师 。', 'wǒ bú shì lǎo shī', "I'm not a teacher."),
            _L('', '安娜 不 是 中国 人 。', 'ān nà bú shì zhōng guó rén', "Anna isn't Chinese."),
            _L('', '陈 老师 不 叫 陈明 。', 'chén lǎo shī bú jiào chén míng', "Teacher Chen isn't called Chen Ming."),
          ],
        ),
        IcGrammar(
          8,
          'Also: 也',
          'subject + 也 + (不) + verb',
          '也 has one place only: after the person and before the verb. English "too" can stand at the end, 也 can\'t. Together '
              'with 不, 也 comes first.',
          [
            _L('', '你 是 学生 ， 我 也 是 学生 。', 'nǐ shì xué sheng wǒ yě shì xué sheng', "You're a student, and so am I."),
            _L('', '陈明 也 姓 陈 。', 'chén míng yě xìng chén', "Chen Ming's family name is Chen too."),
            _L('', '林月 不 是 老师 ， 安娜 也 不 是 老师 。', 'lín yuè bú shì lǎo shī ān nà yě bú shì lǎo shī',
                "Lin Yue isn't a teacher, and neither is Anna."),
          ],
          mistake: ('我是学生也。', '我也是学生。'),
        ),
      ],
      notes: [
        ('Yes and no', '是 is not a word for every "yes". Repeat the verb of the question: 你姓陈吗？ is answered with 我姓陈 or 我不姓陈.'),
        ('Place + 人', 'A country or city followed by 人 is someone from there: 中国人, 美国人, 北京人.'),
      ],
    ),
  ],
  readingTitle: 'Hello from Lin Yue',
  reading: [
    _L('', '你 好 ！ 我 姓 林 ， 叫 林月 。', 'nǐ hǎo wǒ xìng lín jiào lín yuè', "Hello! My family name is Lin, and I'm Lin Yue."),
    _L('', '我 是 学生 。 我 是 中国 人 ， 是 北京 人 。', 'wǒ shì xué sheng wǒ shì zhōng guó rén shì běi jīng rén',
        "I'm a student. I'm Chinese, from Beijing."),
    _L('', '陈明 也 是 中国 人 ， 不 是 北京 人 。', 'chén míng yě shì zhōng guó rén bú shì běi jīng rén',
        "Chen Ming is Chinese too, but he isn't from Beijing."),
    _L('', '安娜 不 是 中国 人 ， 是 美国 人 。', 'ān nà bú shì zhōng guó rén shì měi guó rén', "Anna isn't Chinese, she's American."),
    _L('', '你 呢 ？ 你 叫 什么 名字 ？ 你 也 是 学生 吗 ？', 'nǐ ne nǐ jiào shén me míng zi nǐ yě shì xué sheng ma',
        'And you? What is your name? Are you a student too?'),
  ],
  listens: [
    IcListen('你 叫 什么 名字 ？', ['What is your name?', 'What is your family name?', 'Are you a student?']),
    IcListen('我 不 是 老师 。', ["I'm not a teacher.", "I'm a teacher too.", "I'm not a student."]),
    IcListen('陈明 也 是 学生 。', ['Chen Ming is a student too.', "Chen Ming isn't a student.", 'Is Chen Ming a student?']),
    IcListen('请 问 ， 你 贵 姓 ？', ['May I ask your family name?', 'Excuse me, are you a teacher?', 'Excuse me, are you Chinese?']),
    IcListen('安娜 是 纽约 人 吗 ？', ['Is Anna from New York?', 'Anna is from New York.', 'Is Anna from Beijing?']),
    IcListen('我 姓 林 ， 不 姓 陈 。', ['My family name is Lin, not Chen.', 'My family name is Chen, not Lin.', "I'm called Lin Chen."]),
    IcListen('你 也 是 美国 人 吗 ？', ['Are you American too?', 'Are you Chinese too?', "You're American too."]),
    IcListen('林月 不 是 老师 ， 是 学生 。',
        ['Lin Yue is a student, not a teacher.', 'Lin Yue is a teacher, not a student.', 'Lin Yue is neither a teacher nor a student.']),
  ],
  fills: [
    TbFill('我 ＿ 林 ， 叫 林月 。', ['姓', '是', '贵'], "My family name is Lin, and I'm called Lin Yue."),
    TbFill('你 ＿ 什么 名字 ？', ['叫', '姓', '问'], 'What is your name?'),
    TbFill('我 是 学生 。 你 ＿ ？', ['呢', '吗', '也'], "I'm a student. And you?"),
    TbFill('安娜 是 美国 人 ＿ ？', ['吗', '什么', '不'], 'Is Anna American?'),
    TbFill('陈明 是 学生 ， 林月 ＿ 是 学生 。', ['也', '不', '吗'], 'Chen Ming is a student, and Lin Yue is a student too.'),
    TbFill('我 ＿ 是 老师 ， 我 是 学生 。', ['不', '也', '呢'], "I'm not a teacher, I'm a student."),
    TbFill('请 问 ， 你 ＿ 姓 ？', ['贵', '好', '叫'], 'May I ask your family name?'),
    TbFill('林月 ＿ 北京 人 。', ['是', '叫', '姓'], 'Lin Yue is from Beijing.'),
  ],
  orders: [
    TbOrder('你 叫 什么 名字 ？', 'What is your name?'),
    TbOrder('我 也 是 学生 。', "I'm a student too."),
    TbOrder('陈 老师 不 是 美国 人 。', "Teacher Chen isn't American."),
    TbOrder('你 是 林 小姐 吗 ？', 'Are you Miss Lin?'),
    TbOrder('我 姓 陈 ， 叫 陈明 。', "My family name is Chen, and I'm called Chen Ming."),
    TbOrder('安娜 也 不 是 老师 。', "Anna isn't a teacher either."),
  ],
  translations: [
    IcTranslate('My family name is Li.', [('我姓李', 'wǒ xìng lǐ')]),
    IcTranslate('What is your name?', [
      ('你叫什么名字', 'nǐ jiào shénme míngzi'),
      ('你叫什么', 'nǐ jiào shénme'),
      ('你的名字是什么', 'nǐ de míngzi shì shénme'),
      ('你的名字叫什么', 'nǐ de míngzi jiào shénme'),
      ('您叫什么名字', 'nín jiào shénme míngzi'),
    ]),
    IcTranslate("I'm not a teacher.", [('我不是老师', 'wǒ bú shì lǎoshī')]),
    IcTranslate('Are you Chinese?', [
      ('你是中国人吗', 'nǐ shì Zhōngguó rén ma'),
      ('你是不是中国人', 'nǐ shì bú shì Zhōngguó rén'),
      ('您是中国人吗', 'nín shì Zhōngguó rén ma'),
    ]),
    IcTranslate("I'm a student too.", [('我也是学生', 'wǒ yě shì xuésheng')]),
    IcTranslate('Mr Wang is from Beijing.', [('王先生是北京人', 'Wáng xiānsheng shì Běijīng rén')]),
  ],
  asks: [
    TbAsk('林月 是 学生 吗 ？', 'Is Lin Yue a student?', ['林月 是 学生 。', '林月 是 老师 。', '林月 不 是 学生 。']),
    TbAsk('陈明 是 北京 人 吗 ？', 'Is Chen Ming from Beijing?', ['陈明 不 是 北京 人 。', '陈明 是 北京 人 。', '陈明 是 美国 人 。']),
    TbAsk('安娜 是 中国 人 吗 ？', 'Is Anna Chinese?', ['不 是 ， 是 美国 人 。', '是 ， 是 中国 人 。', '不 是 ， 是 北京 人 。']),
  ],
);
