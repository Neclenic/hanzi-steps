// HSK 2 of the 2025 HSK 3.0 syllabus: every level 2 word that isn't in the HSK 1 course.
// Every example sentence is original and only uses words taught before it, or in the same
// lesson. The tests check this, and that no level word is missing (see hsk_levels.dart).

import 'course.dart';

const _v = LessonKind.vocab;

const hsk2Units = <Unit>[
  Unit('Colours and looks', 'Describe people and things', 0xFFB5179E, tag: 'HSK 2 · Unit 1', level: 2, [
    Lesson(id: 'h2-col-1', title: 'Colours', subtitle: '红色 · 白色 · 黑色', kind: _v, words: [
      W('颜色', 'yánsè', 'colour'),
      W('红色', 'hóngsè', 'red', note: 'The HSK list has 红 (red); people usually say 红色, "red colour".'),
      W('白色', 'báisè', 'white', note: 'The HSK list has 白; 白色 is "white colour".'),
      W('黑色', 'hēisè', 'black', note: 'The HSK list has 黑; 黑色 is "black colour".'),
      W('长', 'cháng', 'long'),
    ], sentences: [
      S(['我', '喜欢', '红色'], 'wǒ xǐhuan hóngsè', 'I like red.'),
      S(['你', '喜欢', '什么', '颜色'], 'nǐ xǐhuan shénme yánsè', 'What colour do you like?'),
      S(['这', '是', '我', '的', '新', '衣服'], 'zhè shì wǒ de xīn yīfu', 'These are my new clothes.'),
    ]),
    Lesson(id: 'h2-col-2', title: 'What people look like', subtitle: '高 · 最 · 眼睛', kind: _v, words: [
      W('高', 'gāo', 'tall / high'),
      W('最', 'zuì', 'most / -est', note: '最好 = best, 最大 = biggest.'),
      W('眼睛', 'yǎnjing', 'eye'),
      W('笑', 'xiào', 'to smile / to laugh'),
    ], sentences: [
      S(['他', '非常', '高'], 'tā fēicháng gāo', 'He is extremely tall.'),
      S(['你', '的', '猫', '真', '漂亮'], 'nǐ de māo zhēn piàoliang', 'Your cat is really pretty.'),
      S(['她', '的', '眼睛', '很', '大'], 'tā de yǎnjing hěn dà', 'Her eyes are big.'),
    ]),
  ]),
  Unit('Café and restaurant', 'Order food and drinks', 0xFF795548, tag: 'HSK 2 · Unit 2', level: 2, [
    Lesson(id: 'h2-food-2', title: 'Ordering food', subtitle: '鱼 · 羊肉 · 西瓜', kind: _v, words: [
      W('鱼', 'yú', 'fish'),
      W('羊肉', 'yángròu', 'lamb (meat)'),
      W('西瓜', 'xīguā', 'watermelon'),
      W('服务员', 'fúwùyuán', 'waiter / waitress'),
    ], sentences: [
      S(['服务员', '我', '要', '茶'], 'fúwùyuán, wǒ yào chá', "Waiter, I'd like tea."),
      S(['我', '要', '两', '个', '鸡蛋'], 'wǒ yào liǎng ge jīdàn', 'I want two eggs.'),
      S(['我', '不', '吃', '羊肉'], 'wǒ bù chī yángròu', "I don't eat lamb."),
      S(['苹果', '比', '西瓜', '便宜'], 'píngguǒ bǐ xīguā piányi', 'Apples are cheaper than watermelons.'),
    ]),
  ]),
  Unit('My day', 'Getting up, working and resting', 0xFF5C6BC0, tag: 'HSK 2 · Unit 3', level: 2, [
    Lesson(id: 'h2-day-3', title: 'Plans', subtitle: '准备 · 开始 · 一起', kind: _v, words: [
      W('准备', 'zhǔnbèi', 'to prepare / to plan to'),
      W('开始', 'kāishǐ', 'to start'),
      W('等', 'děng', 'to wait'),
      W('一起', 'yìqǐ', 'together'),
      W('每', 'měi', 'every'),
    ], sentences: [
      S(['我们', '一起', '去', '吧'], 'wǒmen yìqǐ qù ba', "Let's go together."),
      S(['请', '等', '一下'], 'qǐng děng yíxià', 'Please wait a moment.'),
      S(['电影', '几', '点', '开始'], 'diànyǐng jǐ diǎn kāishǐ', 'What time does the film start?'),
    ]),
  ]),
  Unit('Sport and fun', 'Hobbies, birthdays and holidays', 0xFFE09F3E, tag: 'HSK 2 · Unit 4', level: 2, [
    Lesson(id: 'h2-fun-1', title: 'Sports', subtitle: '运动 · 跑步 · 游泳', kind: _v, words: [
      W('运动', 'yùndòng', 'sport / to exercise'),
      W('跑步', 'pǎobù', 'to run / to jog'),
      W('游泳', 'yóuyǒng', 'to swim'),
      W('打篮球', 'dǎ lánqiú', 'to play basketball'),
      W('踢足球', 'tī zúqiú', 'to play football (soccer)'),
      W('身体', 'shēntǐ', 'body / health'),
    ], sentences: [
      S(['我', '喜欢', '游泳'], 'wǒ xǐhuan yóuyǒng', 'I like swimming.'),
      S(['他', '每', '天', '早上', '跑步'], 'tā měi tiān zǎoshang pǎobù', 'He runs every morning.'),
      S(['你', '身体', '好', '吗'], 'nǐ shēntǐ hǎo ma', 'How is your health?'),
    ]),
    Lesson(id: 'h2-fun-2', title: 'Having fun', subtitle: '唱歌 · 跳舞 · 旅游', kind: _v, words: [
      W('唱歌', 'chànggē', 'to sing'),
      W('跳舞', 'tiàowǔ', 'to dance'),
      W('旅游', 'lǚyóu', 'to travel (for fun)'),
      W('生日', 'shēngrì', 'birthday'),
      W('快乐', 'kuàilè', 'happy (joyful)'),
    ], sentences: [
      S(['生日', '快乐'], 'shēngrì kuàilè', 'Happy birthday!'),
      S(['我们', '去', '唱歌', '吧'], 'wǒmen qù chànggē ba', "Let's go and sing."),
      S(['我', '想', '去', '中国', '旅游'], 'wǒ xiǎng qù Zhōngguó lǚyóu', 'I would like to travel to China.'),
    ]),
  ]),
  Unit('Finding the way', 'Left, right, near and far', 0xFF6D4C41, tag: 'HSK 2 · Unit 5', level: 2, [
    Lesson(id: 'h2-way-1', title: 'Left and right', subtitle: '左边 · 右边 · 旁边', kind: _v, words: [
      W('左边', 'zuǒbian', 'left side'),
      W('右边', 'yòubian', 'right side'),
      W('旁边', 'pángbiān', 'next to'),
      W('往', 'wǎng', 'towards', note: '往左 = to the left, 往前 = straight ahead.'),
      W('走', 'zǒu', 'to walk / to leave'),
    ], sentences: [
      S(['商店', '在', '学校', '旁边'], 'shāngdiàn zài xuéxiào pángbiān', 'The shop is next to the school.'),
      S(['往', '右边', '走'], 'wǎng yòubian zǒu', 'Go to the right.'),
      S(['他', '走', '了'], 'tā zǒu le', 'He has left.'),
    ]),
    Lesson(id: 'h2-way-2', title: 'Near and far', subtitle: '离 · 远 · 近', kind: _v, words: [
      W('离', 'lí', 'away from (distance)', note: 'A 离 B 很远 = A is far from B.'),
      W('远', 'yuǎn', 'far'),
      W('近', 'jìn', 'near'),
      W('路', 'lù', 'road'),
      W('从', 'cóng', 'from'),
    ], sentences: [
      S(['医院', '离', '这儿', '远', '吗'], 'yīyuàn lí zhèr yuǎn ma', 'Is the hospital far from here?'),
      S(['我', '家', '离', '学校', '很', '近'], 'wǒ jiā lí xuéxiào hěn jìn', 'My home is close to the school.'),
      S(['我', '从', '北京', '来'], 'wǒ cóng Běijīng lái', 'I come from Beijing.'),
    ]),
    Lesson(id: 'h2-way-3', title: 'Bus and train', subtitle: '公共汽车 · 机场 · 火车站', kind: _v, words: [
      W('公共汽车', 'gōnggòng qìchē', 'bus'),
      W('机场', 'jīchǎng', 'airport'),
      W('火车站', 'huǒchēzhàn', 'train station'),
      W('宾馆', 'bīnguǎn', 'hotel'),
      W('快', 'kuài', 'fast'),
      W('慢', 'màn', 'slow'),
    ], sentences: [
      S(['我', '坐', '公共汽车', '去', '机场'], 'wǒ zuò gōnggòng qìchē qù jīchǎng', 'I take the bus to the airport.'),
      S(['火车站', '在', '哪儿'], 'huǒchēzhàn zài nǎr', 'Where is the train station?'),
      S(['请', '说', '慢', '一点儿'], 'qǐng shuō màn yìdiǎnr', 'Please speak a bit more slowly.'),
    ]),
  ]),
  Unit('Home and school', 'Rooms, classes and tests', 0xFF00838F, tag: 'HSK 2 · Unit 6', level: 2, [
    Lesson(id: 'h2-home-3', title: 'Right or wrong?', subtitle: '懂 · 意思 · 错', kind: _v, words: [
      W('懂', 'dǒng', 'to understand'),
      W('意思', 'yìsi', 'meaning'),
      W('错', 'cuò', 'wrong'),
      W('告诉', 'gàosu', 'to tell'),
      W('铅笔', 'qiānbǐ', 'pencil'),
      W('报纸', 'bàozhǐ', 'newspaper'),
    ], sentences: [
      S(['你', '懂', '吗'], 'nǐ dǒng ma', 'Do you understand?'),
      S(['这', '个', '字', '是', '什么', '意思'], 'zhège zì shì shénme yìsi', 'What does this character mean?'),
      S(['你', '是', '对', '的'], 'nǐ shì duì de', "You're right."),
      S(['请', '告诉', '我'], 'qǐng gàosu wǒ', 'Please tell me.'),
    ]),
  ]),
  Unit('Health and weather', 'Feeling ill, sun and snow', 0xFFF57C00, tag: 'HSK 2 · Unit 7', level: 2, [
    Lesson(id: 'h2-wx-1', title: 'Feeling ill', subtitle: '药 · 可能 · 希望', kind: _v, words: [
      W('药', 'yào', 'medicine', note: 'Sounds the same as 要 (to want).'),
      W('可能', 'kěnéng', 'maybe / possible'),
      W('希望', 'xīwàng', 'to hope'),
      W('别', 'bié', "don't (do)"),
    ], sentences: [
      S(['我', '妈妈', '生病', '了'], 'wǒ māma shēngbìng le', 'My mum is ill.'),
      S(['别', '说', '了'], 'bié shuō le', 'Stop talking.'),
      S(['我', '觉得', '很', '冷'], 'wǒ juéde hěn lěng', 'I feel cold.'),
      S(['他', '可能', '不', '来'], 'tā kěnéng bù lái', "He may not come."),
    ]),
  ]),
  Unit('Talking with people', 'Help, reasons and little words', 0xFF2E86AB, tag: 'HSK 2 · Unit 8', level: 2, [
    Lesson(id: 'h2-talk-1', title: 'Helping out', subtitle: '帮助 · 介绍 · 送', kind: _v, words: [
      W('帮助', 'bāngzhù', 'to help'),
      W('介绍', 'jièshào', 'to introduce'),
      W('送', 'sòng', 'to give (as a gift) / to see off'),
      W('让', 'ràng', 'to let / to make (someone do)'),
    ], sentences: [
      S(['谢谢', '你', '的', '帮助'], 'xièxie nǐ de bāngzhù', 'Thank you for your help.'),
      S(['我', '介绍', '一下'], 'wǒ jièshào yíxià', 'Let me introduce (myself / someone).'),
      S(['我', '不', '知道'], 'wǒ bù zhīdào', "I don't know."),
      S(['请', '给', '我', '水'], 'qǐng gěi wǒ shuǐ', 'Please give me some water.'),
    ]),
    Lesson(id: 'h2-talk-2', title: 'Because and why', subtitle: '为什么 · 因为 · 所以', kind: _v, words: [
      W('为什么', 'wèishénme', 'why'),
      W('因为', 'yīnwèi', 'because'),
      W('所以', 'suǒyǐ', 'so / therefore', note: '因为…所以… = because …, so …'),
      W('虽然', 'suīrán', 'although'),
      W('但是', 'dànshì', 'but', note: '虽然…但是… = although …, (but) …'),
    ], sentences: [
      S(['你', '为什么', '不', '来'], 'nǐ wèishénme bù lái', "Why aren't you coming?"),
      S(['因为', '下雨', '所以', '我', '不', '去'], 'yīnwèi xià yǔ, suǒyǐ wǒ bú qù', "Because it's raining, I'm not going."),
      S(['虽然', '很', '贵', '但是', '很', '好吃'], 'suīrán hěn guì, dànshì hěn hǎochī', "It's expensive, but it's tasty."),
    ]),
    Lesson(id: 'h2-talk-4', title: 'Grammar helpers', subtitle: '得 · 着 · 过', kind: _v, words: [
      W('得', 'de', '(links a verb to how well it is done)', note: '他说得很好 = He speaks well.'),
      W('着', 'zhe', '(shows something is ongoing)', note: '门开着 = The door is open.'),
      W('过', 'guo', '(shows you have done it before)', note: '我去过中国 = I have been to China.'),
      W('事情', 'shìqing', 'matter / thing to do'),
    ], sentences: [
      S(['他', '汉语', '说', '得', '很', '好'], 'tā Hànyǔ shuō de hěn hǎo', 'He speaks Chinese well.'),
      S(['我', '去', '过', '北京'], 'wǒ qù guo Běijīng', 'I have been to Beijing.'),
      S(['我', '有', '事情'], 'wǒ yǒu shìqing', 'I have something to do.'),
    ]),
  ]),
  Unit('Home and family', 'Grandparents, childhood and names', 0xFFB5179E, tag: 'HSK 2 · Unit 9', level: 2, [
    Lesson(id: 'n2-fam-1', title: 'Grandpa, grandma and the kids', subtitle: '爷爷 · 奶奶 · 男孩儿', kind: _v, words: [
      W('爷爷', 'yéye', "grandpa (father's father)"),
      W('奶奶', 'nǎinai', "grandma (father's mother)"),
      W('男孩儿', 'nánháir', 'boy'),
      W('女孩儿', 'nǚháir', 'girl'),
      W('小孩儿', 'xiǎoháir', 'small child (spoken)'),
      W('自己', 'zìjǐ', 'oneself / own'),
    ], sentences: [
      S(['奶奶', '做', '的', '饺子', '最', '好吃'], 'nǎinai zuò de jiǎozi zuì hǎochī', "Grandma's dumplings are the best."),
      S(['爷爷', '每', '天', '早上', '运动'], 'yéye měi tiān zǎoshang yùndòng', 'Grandpa exercises every morning.'),
      S(['那个', '女孩儿', '是', '我', '妹妹'], 'nàge nǚháir shì wǒ mèimei', 'That girl is my little sister.'),
      S(['我', '自己', '做饭'], 'wǒ zìjǐ zuòfàn', 'I cook for myself.'),
    ]),
    Lesson(id: 'n2-fam-2', title: 'When I was little', subtitle: '姓名 · 名 · 小时候', kind: _v, words: [
      W('姓名', 'xìngmíng', 'full name (on forms)'),
      W('名', 'míng', 'name; (counts people)'),
      W('小时候', 'xiǎo shíhou', 'in childhood / when little'),
      W('从小', 'cóngxiǎo', 'since childhood'),
      W('过年', 'guò nián', 'to celebrate Chinese New Year'),
      W('头', 'tóu', 'head'),
      W('个子', 'gèzi', 'height (of a person)', note: '个子很高 = tall.'),
    ], sentences: [
      S(['请', '写', '你', '的', '姓名'], 'qǐng xiě nǐ de xìngmíng', 'Please write your full name.'),
      S(['我', '小时候', '住', '在', '北京'], 'wǒ xiǎo shíhou zhù zài Běijīng', 'I lived in Beijing when I was little.'),
      S(['她', '从小', '喜欢', '跳舞'], 'tā cóngxiǎo xǐhuan tiàowǔ', 'She has liked dancing since she was a child.'),
      S(['你们', '在', '哪儿', '过年'], 'nǐmen zài nǎr guò nián', 'Where are you spending New Year?'),
    ]),
  ]),
  Unit('Moving around', 'In, out, up, down and back', 0xFFC2185B, tag: 'HSK 2 · Unit 10', level: 2, [
    Lesson(id: 'n2-home-1', title: 'At the door', subtitle: '门 · 门口 · 里面', kind: _v, words: [
      W('门', 'mén', 'door'),
      W('门口', 'ménkǒu', 'doorway / entrance'),
      W('里面', 'lǐmiàn', 'inside / the inside'),
      W('床', 'chuáng', 'bed'),
      W('洗手间', 'xǐshǒujiān', 'toilet / bathroom'),
      W('楼', 'lóu', 'building (with floors)'),
      W('间', 'jiān', '(counts rooms)'),
    ], sentences: [
      S(['我', '在', '门口', '等', '你'], 'wǒ zài ménkǒu děng nǐ', "I'm waiting for you at the entrance."),
      S(['洗手间', '在', '里面'], 'xǐshǒujiān zài lǐmiàn', 'The bathroom is inside.'),
      S(['我', '家', '在', '六', '楼'], 'wǒ jiā zài liù lóu', 'My home is on the sixth floor.'),
      S(['我们', '要', '两', '间', '房间'], 'wǒmen yào liǎng jiān fángjiān', "We'd like two rooms."),
      S(['门', '开', '着'], 'mén kāi zhe', 'The door is open.'),
    ]),
    Lesson(id: 'n2-home-2', title: 'Come in, go out', subtitle: '进 · 出 · 出门', kind: _v, words: [
      W('进', 'jìn', 'to enter / to come in', note: 'Sounds just like 近 (near). 请进！= Come in, please!'),
      W('出', 'chū', 'to go out / to come out'),
      W('出门', 'chū mén', 'to leave the house'),
      W('进来', 'jìnlái', 'to come in'),
      W('进去', 'jìnqù', 'to go in'),
      W('出来', 'chūlái', 'to come out'),
      W('出去', 'chūqù', 'to go out'),
    ], sentences: [
      S(['请', '进来', '坐'], 'qǐng jìnlái zuò', 'Please come in and sit down.'),
      S(['我', '八', '点', '出门'], 'wǒ bā diǎn chū mén', 'I leave the house at eight.'),
      S(['他', '出去', '了'], 'tā chūqù le', "He's gone out."),
      S(['你', '快', '出来'], 'nǐ kuài chūlái', 'Come out, quick!'),
      S(['请', '进'], 'qǐng jìn', 'Come in, please.'),
    ]),
    Lesson(id: 'n2-home-3', title: 'Up and down', subtitle: '上来 · 上去 · 下来', kind: _v, words: [
      W('上来', 'shànglái', 'to come up'),
      W('上去', 'shàngqù', 'to go up'),
      W('下来', 'xiàlái', 'to come down'),
      W('下去', 'xiàqù', 'to go down'),
      W('上面', 'shàngmiàn', 'on top / above'),
      W('下面', 'xiàmiàn', 'underneath / below'),
    ], sentences: [
      S(['你', '的', '手机', '在', '桌子', '上面'], 'nǐ de shǒujī zài zhuōzi shàngmiàn', 'Your phone is on the table.'),
      S(['猫', '在', '椅子', '下面'], 'māo zài yǐzi xiàmiàn', 'The cat is under the chair.'),
      S(['我', '在', '下面', '你', '下来', '吧'], 'wǒ zài xiàmiàn nǐ xiàlái ba', "I'm down here, come down."),
      S(['我们', '走', '上去', '吧'], 'wǒmen zǒu shàngqù ba', "Let's walk up."),
    ]),
    Lesson(id: 'n2-home-4', title: 'Left, right and back again', subtitle: '左 · 右 · 外面', kind: _v, words: [
      W('左', 'zuǒ', 'left'),
      W('右', 'yòu', 'right'),
      W('外面', 'wàimiàn', 'outside / the outside'),
      W('回来', 'huílái', 'to come back'),
      W('回去', 'huíqù', 'to go back'),
      W('过来', 'guòlái', 'to come over (here)'),
    ], sentences: [
      S(['你', '什么', '时候', '回来'], 'nǐ shénme shíhou huílái', 'When are you coming back?'),
      S(['外面', '在', '下雨'], 'wàimiàn zài xià yǔ', "It's raining outside."),
      S(['往', '左', '走'], 'wǎng zuǒ zǒu', 'Go left.'),
      S(['你', '过来', '一下'], 'nǐ guòlái yíxià', 'Come here a moment.'),
    ]),
  ]),
  Unit('School and study', 'Classrooms, exams and pens', 0xFF8E24AA, tag: 'HSK 2 · Unit 11', level: 2, [
    Lesson(id: 'n2-sch-1', title: 'The classroom', subtitle: '教室 · 考试 · 考', kind: _v, words: [
      W('教室', 'jiàoshì', 'classroom'),
      W('考试', 'kǎoshì', 'exam / to take an exam'),
      W('考', 'kǎo', 'to take a test'),
      W('题', 'tí', 'question (on a test)'),
      W('班', 'bān', 'class (a group of students)'),
      W('教', 'jiāo', 'to teach'),
      W('开学', 'kāi xué', 'school term starts'),
    ], sentences: [
      S(['我们', '班', '有', '二', '十', '个', '学生'], 'wǒmen bān yǒu èrshí gè xuésheng', 'There are twenty students in our class.'),
      S(['她', '教', '我们', '汉语'], 'tā jiāo wǒmen Hànyǔ', 'She teaches us Chinese.'),
      S(['学校', '九', '月', '开学'], 'xuéxiào jiǔ yuè kāi xué', 'School starts in September.'),
      S(['明天', '的', '考试', '有', '十', '个', '题'], 'míngtiān de kǎoshì yǒu shí gè tí', "Tomorrow's exam has ten questions."),
      S(['明天', '有', '考试'], 'míngtiān yǒu kǎoshì', 'There is an exam tomorrow.'),
      S(['老师', '在', '教室', '里'], 'lǎoshī zài jiàoshì lǐ', 'The teacher is in the classroom.'),
    ]),
    Lesson(id: 'n2-sch-2', title: 'In my school bag', subtitle: '书包 · 本子 · 笔', kind: _v, words: [
      W('书包', 'shūbāo', 'school bag'),
      W('本子', 'běnzi', 'exercise book'),
      W('笔', 'bǐ', 'pen'),
      W('词', 'cí', 'word'),
      W('高中', 'gāozhōng', 'senior high school'),
      W('忘', 'wàng', 'to forget (short form)'),
    ], sentences: [
      S(['你', '的', '书包', '里', '有', '什么'], 'nǐ de shūbāo lǐ yǒu shénme', "What's in your school bag?"),
      S(['这', '是', '谁', '的', '笔'], 'zhè shì shéi de bǐ', 'Whose pen is this?'),
      S(['我', '忘', '了', '这个', '词'], 'wǒ wàng le zhège cí', "I've forgotten this word."),
      S(['哥哥', '在', '上', '高中'], 'gēge zài shàng gāozhōng', 'My older brother is in senior high school.'),
    ]),
    Lesson(id: 'n2-sch-3', title: 'Interesting or boring?', subtitle: '记得 · 有意思 · 没意思', kind: _v, words: [
      W('记得', 'jìde', 'to remember'),
      W('有意思', 'yǒu yìsi', 'interesting'),
      W('没意思', 'méi yìsi', 'boring'),
      W('不错', 'búcuò', 'not bad / pretty good'),
      W('不好意思', 'bù hǎoyìsi', 'excuse me / embarrassed'),
      W('还是', 'háishi', 'or (in questions)'),
    ], sentences: [
      S(['这', '本', '书', '很', '有意思'], 'zhè běn shū hěn yǒu yìsi', 'This book is interesting.'),
      S(['不好意思', '我', '来', '晚', '了'], 'bù hǎoyìsi wǒ lái wǎn le', "Sorry, I'm late."),
      S(['你', '还', '记得', '我', '吗'], 'nǐ hái jìde wǒ ma', 'Do you still remember me?'),
      S(['你', '喜欢', '猫', '还是', '狗'], 'nǐ xǐhuan māo háishi gǒu', 'Do you like cats or dogs?'),
    ]),
  ]),
  Unit('Hobbies and shopping', 'Football, tea and trousers', 0xFFE4572E, tag: 'HSK 2 · Unit 12', level: 2, [
    Lesson(id: 'n2-fun-1', title: 'Ball games', subtitle: '球 · 足球 · 篮球', kind: _v, words: [
      W('球', 'qiú', 'ball'),
      W('足球', 'zúqiú', 'football (soccer)'),
      W('篮球', 'lánqiú', 'basketball'),
      W('踢', 'tī', 'to kick / to play (football)'),
      W('打', 'dǎ', 'to hit / to play (ball games)'),
      W('跑', 'pǎo', 'to run'),
      W('爱好', 'àihào', 'hobby'),
    ], sentences: [
      S(['我', '的', '爱好', '是', '踢', '足球'], 'wǒ de àihào shì tī zúqiú', 'My hobby is playing football.'),
      S(['他', '篮球', '打', '得', '很', '好'], 'tā lánqiú dǎ de hěn hǎo', 'He plays basketball well.'),
      S(['小孩儿', '跑', '得', '很', '快'], 'xiǎoháir pǎo de hěn kuài', 'The child runs fast.'),
    ]),
    Lesson(id: 'n2-fun-2', title: 'Drawing and going online', subtitle: '画 · 上网 · 网上', kind: _v, words: [
      W('画', 'huà', 'to draw / a painting'),
      W('上网', 'shàngwǎng', 'to go online'),
      W('网上', 'wǎngshang', 'online'),
      W('游', 'yóu', 'to swim / to travel'),
      W('飞', 'fēi', 'to fly'),
      W('鸟', 'niǎo', 'bird'),
    ], sentences: [
      S(['我', '在', '网上', '买', '东西'], 'wǒ zài wǎngshang mǎi dōngxi', 'I buy things online.'),
      S(['她', '画', '的', '鸟', '真', '好看'], 'tā huà de niǎo zhēn hǎokàn', 'The bird she drew looks lovely.'),
      S(['鸟', '飞', '走', '了'], 'niǎo fēi zǒu le', 'The bird flew away.'),
      S(['他', '每', '天', '晚上', '上网'], 'tā měi tiān wǎnshang shàngwǎng', 'He goes online every evening.'),
    ]),
    Lesson(id: 'n2-food-1', title: 'Tea or meat?', subtitle: '奶茶 · 红茶 · 绿茶', kind: _v, words: [
      W('奶茶', 'nǎichá', 'milk tea'),
      W('红茶', 'hóngchá', 'black tea'),
      W('绿茶', 'lǜchá', 'green tea'),
      W('肉', 'ròu', 'meat'),
      W('面', 'miàn', 'noodles / flour; side'),
      W('花', 'huā', 'flower / to spend', note: '花钱 = to spend money.'),
      W('绿色', 'lǜsè', 'green', note: 'The HSK list has 绿 (green); people usually say 绿色.'),
    ], sentences: [
      S(['我', '想', '喝', '奶茶'], 'wǒ xiǎng hē nǎichá', "I'd like some milk tea."),
      S(['红茶', '和', '绿茶', '你', '喜欢', '哪个'], 'hóngchá hé lǜchá nǐ xǐhuan nǎge', 'Which do you like, black tea or green tea?'),
      S(['我', '不', '吃', '肉'], 'wǒ bù chī ròu', "I don't eat meat."),
      S(['她', '喜欢', '绿色', '的', '花'], 'tā xǐhuan lǜsè de huā', 'She likes green flowers.'),
    ]),
    Lesson(id: 'n2-shop-1', title: 'At the shopping centre', subtitle: '商场 · 裤子 · 条', kind: _v, words: [
      W('商场', 'shāngchǎng', 'shopping centre'),
      W('裤子', 'kùzi', 'trousers'),
      W('条', 'tiáo', '(counting word for long, thin things)', note: '一条裤子 = a pair of trousers, 一条鱼 = a fish.'),
      W('包', 'bāo', 'bag'),
      W('拿', 'ná', 'to take / to hold'),
      W('万', 'wàn', 'ten thousand'),
    ], sentences: [
      S(['这', '条', '裤子', '太', '长', '了'], 'zhè tiáo kùzi tài cháng le', 'These trousers are too long.'),
      S(['我们', '去', '商场', '买', '衣服', '吧'], 'wǒmen qù shāngchǎng mǎi yīfu ba', "Let's go to the shopping centre to buy clothes."),
      S(['他', '拿', '了', '我', '的', '包'], 'tā ná le wǒ de bāo', 'He took my bag.'),
    ]),
  ]),
  Unit('Around town', 'Buses, tickets and trips abroad', 0xFF5C6BC0, tag: 'HSK 2 · Unit 13', level: 2, [
    Lesson(id: 'n2-town-1', title: 'Getting to work', subtitle: '公交车 · 地铁 · 站', kind: _v, words: [
      W('公交车', 'gōngjiāochē', 'bus (short, everyday)'),
      W('地铁', 'dìtiě', 'subway / underground'),
      W('站', 'zhàn', 'to stand / a stop (station)'),
      W('车站', 'chēzhàn', 'station / bus stop'),
      W('打车', 'dǎ chē', 'to take a taxi'),
      W('走路', 'zǒu lù', 'to walk'),
    ], sentences: [
      S(['我', '坐', '地铁', '上班'], 'wǒ zuò dìtiě shàngbān', 'I take the underground to work.'),
      S(['车站', '离', '这儿', '不', '远'], 'chēzhàn lí zhèr bù yuǎn', "The station isn't far from here."),
      S(['他', '每', '天', '走路', '去', '学校'], 'tā měi tiān zǒu lù qù xuéxiào', 'He walks to school every day.'),
      S(['太', '晚', '了', '我们', '打车', '吧'], 'tài wǎn le wǒmen dǎ chē ba', "It's too late, let's take a taxi."),
    ]),
    Lesson(id: 'n2-town-2', title: 'Tickets and hotels', subtitle: '酒店 · 药店 · 门票', kind: _v, words: [
      W('酒店', 'jiǔdiàn', 'hotel (modern, larger)'),
      W('药店', 'yàodiàn', 'pharmacy'),
      W('门票', 'ménpiào', 'entrance ticket'),
      W('机票', 'jīpiào', 'plane ticket'),
      W('路上', 'lùshang', 'on the way'),
    ], sentences: [
      S(['我', '在', '网上', '买', '了', '机票'], 'wǒ zài wǎngshang mǎi le jīpiào', 'I bought the plane ticket online.'),
      S(['药店', '在', '酒店', '旁边'], 'yàodiàn zài jiǔdiàn pángbiān', 'The pharmacy is next to the hotel.'),
      S(['他', '在', '路上'], 'tā zài lùshang', "He's on his way."),
    ]),
    Lesson(id: 'n2-town-3', title: 'Going abroad', subtitle: '出国 · 外国 · 周', kind: _v, words: [
      W('出国', 'chū guó', 'to go abroad'),
      W('外国', 'wàiguó', 'foreign country'),
      W('周', 'zhōu', 'week (short, written)'),
      W('过去', 'guòqù', 'the past / to go over'),
      W('位', 'wèi', '(polite counting word for people)', note: '这位老师 = this teacher.'),
      W('经常', 'jīngcháng', 'often'),
    ], sentences: [
      S(['我', '想', '出国', '学习'], 'wǒ xiǎng chū guó xuéxí', 'I want to study abroad.'),
      S(['他', '有', '很', '多', '外国', '朋友'], 'tā yǒu hěn duō wàiguó péngyou', 'He has many foreign friends.'),
      S(['那', '位', '先生', '是', '谁'], 'nà wèi xiānsheng shì shéi', 'Who is that gentleman?'),
      S(['我', '经常', '坐', '飞机'], 'wǒ jīngcháng zuò fēijī', 'I often travel by plane.'),
    ]),
  ]),
  Unit('Time, feelings and small words', 'Nearly, sometimes, so and like this', 0xFF3BB273, tag: 'HSK 2 · Unit 14', level: 2, [
    Lesson(id: 'n2-time-1', title: 'Soon and sometimes', subtitle: '快要 · 有时 · 时', kind: _v, words: [
      W('快要', 'kuàiyào', 'about to (happen)'),
      W('有时', 'yǒushí', 'sometimes'),
      W('时', 'shí', 'time / when (short form)'),
      W('一会儿', 'yíhuìr', 'a little while'),
      W('正', 'zhèng', 'just (doing) / exactly'),
    ], sentences: [
      S(['快要', '下雨', '了'], 'kuàiyào xià yǔ le', "It's about to rain."),
      S(['我', '想', '休息', '一会儿'], 'wǒ xiǎng xiūxi yíhuìr', 'I want to rest for a while.'),
      S(['我', '有时', '坐', '地铁', '有时', '走路'], 'wǒ yǒushí zuò dìtiě yǒushí zǒu lù', 'Sometimes I take the underground, sometimes I walk.'),
      S(['他', '正', '看', '电视', '呢'], 'tā zhèng kàn diànshì ne', "He's watching TV right now."),
    ]),
    Lesson(id: 'n2-body-1', title: 'It hurts', subtitle: '手 · 疼 · 舒服', kind: _v, words: [
      W('手', 'shǒu', 'hand'),
      W('疼', 'téng', 'to hurt / sore'),
      W('舒服', 'shūfu', 'comfortable / feeling well'),
      W('坏', 'huài', 'bad / broken'),
      W('动', 'dòng', 'to move / to touch'),
      W('起来', 'qǐlai', '(to get up / to start doing)'),
    ], sentences: [
      S(['我', '的', '手', '很', '疼'], 'wǒ de shǒu hěn téng', 'My hand hurts.'),
      S(['我', '今天', '不', '舒服'], 'wǒ jīntiān bù shūfu', "I don't feel well today."),
      S(['手机', '坏', '了'], 'shǒujī huài le', 'The phone is broken.'),
      S(['请', '不要', '动'], 'qǐng búyào dòng', "Please don't move."),
    ]),
    Lesson(id: 'n2-help-1', title: 'Can you help?', subtitle: '帮 · 帮忙 · 打开', kind: _v, words: [
      W('帮', 'bāng', 'to help (someone)'),
      W('帮忙', 'bāngmáng', 'to lend a hand'),
      W('打开', 'dǎkāi', 'to open / to switch on'),
      W('跟', 'gēn', 'with / to follow'),
      W('但', 'dàn', 'but (short, written)'),
    ], sentences: [
      S(['请', '帮', '我', '打开', '门'], 'qǐng bāng wǒ dǎkāi mén', 'Please open the door for me.'),
      S(['谢谢', '你', '来', '帮忙'], 'xièxie nǐ lái bāngmáng', 'Thank you for coming to help.'),
      S(['你', '在', '跟', '谁', '说话'], 'nǐ zài gēn shéi shuōhuà', 'Who are you talking to?'),
      S(['我', '想', '去', '但', '没有', '时间'], 'wǒ xiǎng qù dàn méiyǒu shíjiān', "I want to go, but I don't have time."),
    ]),
    Lesson(id: 'n2-link-1', title: 'So busy, like this', subtitle: '这么 · 那么 · 这样', kind: _v, words: [
      W('这么', 'zhème', 'so / this (much)'),
      W('那么', 'nàme', 'so / that (much); then'),
      W('这样', 'zhèyàng', 'like this'),
      W('那样', 'nàyàng', 'like that'),
      W('啊', 'a', '(adds feeling: "ah!", "oh!")'),
      W('地', 'de', '(turns a word into "-ly")', note: '高兴地说 = to say happily.'),
    ], sentences: [
      S(['你', '怎么', '这么', '忙'], 'nǐ zěnme zhème máng', "How come you're so busy?"),
      S(['这样', '写', '对', '吗'], 'zhèyàng xiě duì ma', 'Is it right to write it like this?'),
      S(['他', '没有', '哥哥', '那么', '高'], 'tā méiyǒu gēge nàme gāo', "He's not as tall as his older brother."),
      S(['她', '高兴', '地', '笑', '了'], 'tā gāoxìng de xiào le', 'She smiled happily.'),
    ]),
  ]),
];
