// Timetable: PDF v1.2 (Fall 2026). day|start|end|subject|teacher
const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
const na = '';

final timetable = <int, List<String>>{
  1: [
    '1|08:30|10:00|Applications of ICT|Dr. M Tausif Irshad',
    '1|11:30|13:00|Math Deficiency - I|Ms. Sehar Urooj',
    '2|10:00|11:30|Applied Physics|Ms. Sunia Waheed',
    '2|12:30|14:30|Islamic Studies|$na',
    '2|14:30|15:30|Pakistan Studies*|Mr. Mudeel Abidi',
    '3|09:30|11:00|Applied Physics|Ms. Sunia Waheed',
    '3|11:00|13:00|Fehm-e-Quran-I*|Mr. Talha Aziz',
    '3|13:00|14:30|Functional English|Mr. Noman Shahzad',
    '3|14:30|15:30|Pakistan Studies*|Mr. Mudeel Abidi',
    '4|08:30|10:00|Applications of ICT|Dr. M Tausif Irshad',
    '4|11:30|13:00|Math Deficiency - I|Ms. Sehar Urooj',
    '4|13:00|14:30|Functional English|Mr. Noman Shahzad',
    '5|08:30|11:30|Digital Logic Design|Dr. Hafiz M. Faisal',
  ],
  3: [
    '1|08:30|10:00|Software Engineering|Mr. Hamid Mumtaz',
    '1|10:00|11:30|Computer Networks*|Mr. Hamid Mumtaz',
    '2|08:30|10:00|Object Oriented Programming|Dr. M Tausif Irshad',
    '2|10:00|11:30|Software Engineering|Mr. Hamid Mumtaz',
    '3|08:30|10:00|Computer Networks*|Mr. Hamid Mumtaz',
    '3|10:00|13:00|Calculus & Analytical Geometry|Ms. Kainat Waheed',
    '3|13:00|15:00|Quran Translation - III|Mr. Talha Aziz',
    '4|08:30|11:30|Database Systems|Dr. Faheem Shoukat',
    '4|11:30|13:00|OOP Lab|Dr. M Tausif Irshad',
    '5|08:30|10:00|Object Oriented Programming|Dr. M Tausif Irshad',
    '5|10:00|11:30|Database Systems Lab|Dr. M Tausif Irshad',
  ],
  5: [
    '1|08:30|11:30|Applied Physics*|Mr. Nauman Mustafa',
    '1|11:30|13:00|Artificial Intelligence|Dr. M Tausif Irshad',
    '2|08:30|10:00|Web Technologies|Mr. Hamid Mumtaz',
    '2|11:30|13:00|Expository Writing*|Ms. Amber Ayaz',
    '2|13:00|15:00|Professional Practices|Ms. Humeria Riaz',
    '3|08:30|10:00|Artificial Intelligence|Dr. M Tausif Irshad',
    '3|11:30|13:00|Web Technologies|Mr. Hamid Mumtaz',
    '4|11:30|13:00|Expository Writing*|Ms. Amber Ayaz',
    '4|13:00|15:00|Quran Translation - V|$na',
    '5|08:30|11:30|Parallel & Distributed Computing|$na',
  ],
  6: [
    '1|10:00|11:30|Machine Learning|Dr. M Tausif Irshad',
    '2|11:30|13:00|Machine Learning|Dr. M Tausif Irshad',
    '2|13:00|15:00|Professional Practices*|Ms. Humeria Riaz',
    '3|10:00|11:30|Software Project Management|Mr. Hamid Mumtaz',
    '3|12:30|14:30|Quran Translation - VI|$na',
    '4|08:30|10:00|Software Project Management|Mr. Hamid Mumtaz',
    '4|11:30|14:30|Mobile Application Development|Dr. Faheem Shoukat',
    '5|08:30|11:30|Parallel & Distributed Computing*|$na',
    '5|11:30|13:00|Software Construction & Development|Dr. Hafiz M. Faisal',
    '5|13:30|15:00|Software Construction & Development|Dr. Hafiz M. Faisal',
  ],
};

const subjects = <int, String>{
  1: 'GE-160 Applications of ICT\nGE-160-L Applications of ICT Lab\nGE-169 Applied Physics\nCC-110 Digital Logic Design\nCC-110-L Digital Logic Design Lab\nGE-163 Islamic Studies\nGE-168 Ideology and Constitution of Pakistan\nGE-190 Functional English\nMD-001 Math Deficiency - I\nHQ-001 Quran Translation - I',
  3: 'CC-211 Object Oriented Programming\nCC-211-L OOP Lab\nCC-210 Computer Organization & Assembly Language\nCC-215 Database Systems\nCC-215-L Database Systems Lab\nCC-212 Software Engineering\nGE-162 Calculus & Analytical Geometry\nHQ-003 Quran Translation - III',
  5: 'CC-310 Artificial Intelligence\nCC-313 Analysis of Algorithms\nDI-322 Web Technologies\nDI-328 Parallel & Distributed Computing\nMS-252 Linear Algebra\nGE-262 Professional Practices\nHQ-005 Quran Translation - V',
  6: 'EI-330 Software Project Management\nEI-333 Mobile Application Development\nEI-335 Machine Learning\nEI-425 Software Quality Engineering\nEI-331 Software Construction & Development\nGE-362 Entrepreneurship\nHQ-006 Quran Translation - VI',
};

List<List<String>> classesOn(int sem, int day) => (timetable[sem] ?? <String>[])
    .map((e) => e.split('|'))
    .where((c) => c[0] == '$day')
    .toList()
  ..sort((a, b) => a[1].compareTo(b[1]));
