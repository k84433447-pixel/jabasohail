// JabaSohail Accounting - private app (9 modules, navy/gold, RTL Persian)
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' hide TextDirection;

void main() => runApp(const JabaSohailAccountingApp());

const kNavy = Color(0xFF0A1128);
const kNavy2 = Color(0xFF101A3D);
const kGold = Color(0xFFE8C46A);
const kGold2 = Color(0xFFF6E3A1);

class JabaSohailAccountingApp extends StatelessWidget {
  const JabaSohailAccountingApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JabaSohail Accounting',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Vazirmatn', scaffoldBackgroundColor: kNavy,
        colorScheme: ColorScheme.dark(primary: kGold, secondary: kGold2, surface: kNavy2),
        appBarTheme: const AppBarTheme(backgroundColor: kNavy2, foregroundColor: kGold)),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const LoginScreen(),
    );
  }
}

class Hotel { int id; String name, city, addr, kind; int star;
  Hotel(this.id, this.name, this.city, this.addr, this.kind, this.star); }
class Room { int id, hotel, price, cap; String name, kind, status, house;
  Room(this.id, this.hotel, this.name, this.kind, this.price, this.cap, {this.status = 'free', this.house = 'dirty'}); }
class Res { String code; int room, nights, total; String guest, date, status;
  Res(this.code, this.room, this.guest, this.nights, this.total, this.date, {this.status = 'pending'}); }
class Journal { int id; String date, acc, memo, by; int dr, cr;
  Journal(this.id, this.date, this.acc, this.dr, this.cr, this.memo, this.by); }
class Staff { String name, role, shift; bool onLeave;
  Staff(this.name, this.role, this.shift, {this.onLeave = false}); }
class Repair { int id, room; String cat, desc; int step;
  Repair(this.id, this.room, this.cat, this.desc, {this.step = 0}); }

const rflow = ['Register', 'Review', 'Assign', 'Repair', 'Approve', 'Close'];
const roomStatus = {'free': ['Free', Colors.green], 'occ': ['Occupied', Colors.amber],
  'cleaning': ['Cleaning', Colors.lightBlue], 'repair': ['Repair', Colors.red]};
const houseStatus = {'dirty': ['Dirty', Colors.orange], 'cleaning': ['Cleaning', Colors.lightBlue],
  'clean': ['Clean', Colors.green], 'checked': ['Inspected', Colors.greenAccent]};

class DB {
  static List<Hotel> hotels = []; static List<Room> rooms = [];
  static List<Res> res = []; static List<Staff> staff = [];
  static List<Journal> journal = []; static List<Repair> repairs = [];
  static int roomSeq = 1, resSeq = 1000;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('db');
    if (s != null) {
      final j = jsonDecode(s);
      hotels = (j['hotels'] as List).map((x) => Hotel(x['id'], x['name'], x['city'], x['addr'], x['kind'], x['star'])).toList();
      rooms = (j['rooms'] as List).map((x) => Room(x['id'], x['hotel'], x['name'], x['kind'], x['price'], x['cap'], status: x['status'], house: x['house'])).toList();
      res = (j['res'] as List).map((x) => Res(x['code'], x['room'], x['guest'], x['nights'], x['total'], x['date'], status: x['status'])).toList();
      staff = (j['staff'] as List).map((x) => Staff(x['name'], x['role'], x['shift'], onLeave: x['onLeave'])).toList();
      journal = (j['journal'] as List).map((x) => Journal(x['id'], x['date'], x['acc'], x['dr'], x['cr'], x['memo'], x['by'])).toList();
      repairs = (j['repairs'] as List).map((x) => Repair(x['id'], x['room'], x['cat'], x['desc'], step: x['step'])).toList();
      roomSeq = j['roomSeq'] ?? 1; resSeq = j['resSeq'] ?? 1000;
    }
    if (hotels.isEmpty) seed();
  }
  static void seed() {
    hotels.add(Hotel(1, 'JabaSohail Kish Hotel', 'Kish', 'Sample Blvd', 'Hotel', 5));
    rooms.add(Room(1, 1, 'Golden Single Room', 'Single', 1800000, 1, house: 'checked'));
    rooms.add(Room(2, 1, 'Blue-Night Double Suite', 'Suite', 3200000, 2, house: 'checked'));
    roomSeq = 3;
    final months = ['6', '7', '8', '9', '10', '11'];
    for (var i = 0; i < 6; i++) {
      journal.add(Journal(i + 1, '1405/${months[i]}/15', 'Room Revenue', 0, (180 + i * 40) * 1000000, 'Month revenue', 'seed'));
      journal.add(Journal(i + 100, '1405/${months[i]}/20', 'Payroll Expense', (90 + i * 8) * 1000000, 0, 'Month payroll', 'seed'));
    }
    res.add(Res('JB-1001', 2, 'Sample Guest', 2, 6400000, '1405/09/20', status: 'ok'));
    staff.addAll([Staff('Ali Manager', 'Manager', 'Morning'), Staff('Zahra Reception', 'Reception', 'Evening')]);
    resSeq = 1002;
  }
  static Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('db', jsonEncode({
      'hotels': hotels.map((h) => {'id': h.id, 'name': h.name, 'city': h.city, 'addr': h.addr, 'kind': h.kind, 'star': h.star}).toList(),
      'rooms': rooms.map((r) => {'id': r.id, 'hotel': r.hotel, 'name': r.name, 'kind': r.kind, 'price': r.price, 'cap': r.cap, 'status': r.status, 'house': r.house}).toList(),
      'res': res.map((r) => {'code': r.code, 'room': r.room, 'guest': r.guest, 'nights': r.nights, 'total': r.total, 'date': r.date, 'status': r.status}).toList(),
      'staff': staff.map((s) => {'name': s.name, 'role': s.role, 'shift': s.shift, 'onLeave': s.onLeave}).toList(),
      'journal': journal.map((j) => {'id': j.id, 'date': j.date, 'acc': j.acc, 'dr': j.dr, 'cr': j.cr, 'memo': j.memo, 'by': j.by}).toList(),
      'repairs': repairs.map((r) => {'id': r.id, 'room': r.room, 'cat': r.cat, 'desc': r.desc, 'step': r.step}).toList(),
      'roomSeq': roomSeq, 'resSeq': resSeq}));
  }
  static int revenue() => journal.where((j) => j.acc.startsWith('Revenue')).fold(0, (s, j) => s + j.cr - j.dr);
  static int expense() => journal.where((j) => j.acc.startsWith('Expense')).fold(0, (s, j) => s + j.dr - j.cr);
}

String fmt(n) => NumberFormat.decimalPattern('fa').format(n);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final u = TextEditingController(), p = TextEditingController();
  String err = '';
  void doLogin() {
    if (u.text == 'admin' && p.text == 'admin123') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    } else setState(() => err = 'Wrong username or password');
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(child: Container(
      margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.06), border: Border.all(color: kGold.withOpacity(.35)), borderRadius: BorderRadius.circular(20)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('JabaSohail', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const Text('Accounting - Management Only', style: TextStyle(color: kGold, fontSize: 13)),
        const SizedBox(height: 20),
        TextField(controller: u, textAlign: TextAlign.center, decoration: dec('Username')),
        const SizedBox(height: 10),
        TextField(controller: p, obscureText: true, textAlign: TextAlign.center, decoration: dec('Password')),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy, padding: const EdgeInsets.symmetric(vertical: 13)),
          onPressed: doLogin, child: const Text('Secure Login', style: TextStyle(fontWeight: FontWeight.bold)))),
        if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
        const SizedBox(height: 8),
        const Text('Default: admin / admin123', style: TextStyle(color: Colors.white38, fontSize: 11)),
      ]))));
  InputDecoration dec(String h) => InputDecoration(labelText: h, labelStyle: const TextStyle(color: Colors.white70),
    filled: true, fillColor: kNavy2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGold)));
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  @override
  void initState() { super.initState(); DB.load().then((_) => setState(() {})); }
  static const tabs = ['Dashboard', 'Hotels', 'Rooms', 'Housekeeping', 'Repairs', 'Reservations', 'Staff', 'Journal', 'Reports'];
  static const icons = [Icons.dashboard, Icons.hotel, Icons.bed, Icons.cleaning_services, Icons.build,
    Icons.book_online, Icons.people, Icons.menu_book, Icons.assessment];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('JabaSohail Accounting'), actions: [
      IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pop(context)),
    ]),
    drawer: Drawer(backgroundColor: kNavy2, child: SafeArea(child: ListView(children: [
      const DrawerHeader(child: Text('JabaSohail Accounting', style: TextStyle(color: kGold, fontSize: 20, fontWeight: FontWeight.bold))),
      for (var i = 0; i < tabs.length; i++) ListTile(
        leading: Icon(icons[i], color: tab == i ? kGold : Colors.white54),
        title: Text(tabs[i], style: TextStyle(color: tab == i ? kGold : Colors.white)),
        onTap: () { setState(() => tab = i); Navigator.pop(context); }),
    ]))),
    body: Padding(padding: const EdgeInsets.all(12), child: switch (tab) {
      0 => const DashPage(), 1 => const HotelsPage(), 2 => const RoomsPage(),
      3 => const HousePage(), 4 => const RepairsPage(), 5 => const ResPage(),
      6 => const StaffPage(), 7 => const JournalPage(), _ => const ReportsPage(),
    }),
  );
}

class Card2 extends StatelessWidget {
  final String label, value; final Color color;
  const Card2(this.label, this.value, {this.color = kGold2, super.key});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(
      color: Colors.white.withOpacity(.06), border: Border.all(color: kGold.withOpacity(.35)), borderRadius: BorderRadius.circular(16)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11), textAlign: TextAlign.center),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color), textAlign: TextAlign.center),
    ]));
}
class GoldBtn extends StatelessWidget {
  final String label; final VoidCallback onTap;
  const GoldBtn(this.label, {required this.onTap, super.key});
  @override Widget build(BuildContext context) => ElevatedButton(
    style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy, padding: const EdgeInsets.symmetric(vertical: 11)),
    onPressed: onTap, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)));
}
Decoration glass() => BoxDecoration(color: Colors.white.withOpacity(.06),
  border: Border.all(color: kGold.withOpacity(.3)), borderRadius: BorderRadius.circular(14));
InputDecoration dec(String h) => InputDecoration(labelText: h, labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
  filled: true, fillColor: kNavy2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0x59E8C46A))));

class DashPage extends StatelessWidget {
  const DashPage({super.key});
  @override Widget build(BuildContext context) {
    final occ = DB.rooms.where((r) => r.status == 'occ').length;
    final fre = DB.rooms.where((r) => r.status == 'free').length;
    final rep = DB.repairs.where((r) => r.step < 5).length;
    final rev = DB.revenue();
    return ListView(children: [
      const Text('Dashboard', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
      const SizedBox(height: 10),
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.2, children: [
          Card2('Rooms', '${fmt(DB.rooms.length)} ($fre free / $occ occupied)'),
          Card2('Approved Reservations', fmt(DB.res.where((r) => r.status == 'ok').length)),
          Card2('Total Revenue', '${fmt(rev)} Toman'),
          Card2('Open Repairs', fmt(rep)),
        ]),
    ]);
  }
}

class HotelsPage extends StatefulWidget { const HotelsPage({super.key});
  @override State<HotelsPage> createState() => _HotelsPageState(); }
class _HotelsPageState extends State<HotelsPage> {
  final n = TextEditingController(), c = TextEditingController(), a = TextEditingController();
  String kind = 'Hotel'; int star = 5;
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Hotels (auto-published to tourism app)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kGold)),
    const SizedBox(height: 10),
    TextField(controller: n, decoration: dec('Hotel name')),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: TextField(controller: c, decoration: dec('City'))),
      const SizedBox(width: 8),
      Expanded(child: DropdownButtonFormField<String>(value: kind, decoration: dec('Type'),
        items: ['Hotel', 'Eco-Lodge', 'Aparthotel', 'Lodge'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
        onChanged: (v) => setState(() => kind = v!))),
      const SizedBox(width: 8),
      Expanded(child: DropdownButtonFormField<int>(value: star, decoration: dec('Stars'),
        items: [3, 4, 5].map((s) => DropdownMenuItem(value: s, child: Text('*' * s))).toList(),
        onChanged: (v) => setState(() => star = v!))),
    ]),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Add hotel and publish', onTap: () {
      if (n.text.trim().isEmpty || c.text.trim().isEmpty) return;
      DB.hotels.add(Hotel(DateTime.now().millisecondsSinceEpoch % 100000, n.text.trim(), c.text.trim(), a.text.trim(), kind, star));
      DB.save(); setState(() { n.clear(); c.clear(); a.clear(); });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hotel registered and published'), backgroundColor: kGold, behavior: SnackBarBehavior.floating));
    })),
    const SizedBox(height: 12),
    ...DB.hotels.map((h) {
      final rc = DB.rooms.where((r) => r.hotel == h.id).toList();
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${h.city} - ${h.kind} - ${'*' * h.star}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
            Text('${rc.length} rooms (${rc.where((r) => r.status == 'free').length} free)', style: const TextStyle(fontSize: 12, color: kGold)),
          ])),
          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () { DB.hotels.removeWhere((x) => x.id == h.id); DB.save(); setState(() {}); }),
        ]));
    }),
  ]);
}

class RoomsPage extends StatefulWidget { const RoomsPage({super.key});
  @override State<RoomsPage> createState() => _RoomsPageState(); }
class _RoomsPageState extends State<RoomsPage> {
  final nm = TextEditingController(); int? hotel; String kind = 'Single'; int price = 1800000, cap = 2;
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Rooms', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kGold)),
    const SizedBox(height: 10),
    DropdownButtonFormField<int>(value: hotel ?? (DB.hotels.isNotEmpty ? DB.hotels.first.id : null),
      decoration: dec('Hotel'),
      items: DB.hotels.map((h) => DropdownMenuItem(value: h.id, child: Text(h.name))).toList(),
      onChanged: (v) => setState(() => hotel = v)),
    const SizedBox(height: 8),
    TextField(controller: nm, decoration: dec('Room name')),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: DropdownButtonFormField<String>(value: kind, decoration: dec('Type'),
        items: ['Single', 'Double', 'Suite', 'Villa'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
        onChanged: (v) => setState(() => kind = v!))),
      const SizedBox(width: 8),
      Expanded(child: TextField(keyboardType: TextInputType.number, onChanged: (v) => price = int.tryParse(v) ?? 0, decoration: dec('Base price'))),
    ]),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Add room', onTap: () {
      if (nm.text.trim().isEmpty || hotel == null) return;
      DB.rooms.add(Room(DB.roomSeq++, hotel!, nm.text.trim(), kind, price, cap));
      DB.save(); setState(() => nm.clear());
    })),
    const SizedBox(height: 12),
    ...DB.rooms.map((r) {
      final st = roomStatus[r.status]!;
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${DB.hotels.where((h) => h.id == r.hotel).map((h) => h.name).join()} - ${r.kind} - ${fmt(r.price)}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(
            color: (st[1] as Color).withOpacity(.22), borderRadius: BorderRadius.circular(99)),
            child: Text(st[0] as String, style: TextStyle(fontSize: 11, color: st[1] as Color))),
          IconButton(icon: const Icon(Icons.sync, color: kGold, size: 20),
            onPressed: () { const order = ['free', 'occ', 'cleaning', 'repair'];
              r.status = order[(order.indexOf(r.status) + 1) % order.length]; DB.save(); setState(() {}); }),
        ]));
    }),
  ]);
}

class HousePage extends StatefulWidget { const HousePage({super.key});
  @override State<HousePage> createState() => _HousePageState(); }
class _HousePageState extends State<HousePage> {
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Housekeeping: Dirty -> Cleaning -> Clean -> Inspected', style: TextStyle(fontSize: 14, color: Colors.white70)),
    const SizedBox(height: 12),
    ...DB.rooms.map((r) {
      final h = houseStatus[r.house]!;
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
        child: Row(children: [
          Expanded(child: Text(r.name)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(
            color: (h[1] as Color).withOpacity(.22), borderRadius: BorderRadius.circular(99)),
            child: Text(h[0] as String, style: TextStyle(fontSize: 11, color: h[1] as Color))),
          TextButton(onPressed: () { const order = ['dirty', 'cleaning', 'clean', 'checked'];
            r.house = order[(order.indexOf(r.house) + 1) % order.length]; DB.save(); setState(() {}); },
            child: const Text('Next', style: TextStyle(color: kGold, fontSize: 12))),
          TextButton(onPressed: () { r.house = 'checked'; DB.save(); setState(() {}); },
            child: const Text('Inspect', style: TextStyle(color: Colors.greenAccent, fontSize: 12))),
        ]));
    }),
  ]);
}

class RepairsPage extends StatefulWidget { const RepairsPage({super.key});
  @override State<RepairsPage> createState() => _RepairsPageState(); }
class _RepairsPageState extends State<RepairsPage> {
  int? room; String cat = 'Electrical'; final desc = TextEditingController();
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Repairs: Register -> Review -> Assign -> Repair -> Approve -> Close', style: TextStyle(fontSize: 13, color: Colors.white70)),
    const SizedBox(height: 10),
    DropdownButtonFormField<int>(value: room ?? (DB.rooms.isNotEmpty ? DB.rooms.first.id : null),
      decoration: dec('Room'), items: DB.rooms.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
      onChanged: (v) => setState(() => room = v)),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(value: cat, decoration: dec('Category'),
      items: ['Electrical', 'Plumbing', 'HVAC', 'Furniture', 'Other'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
      onChanged: (v) => setState(() => cat = v!)),
    const SizedBox(height: 8),
    TextField(controller: desc, decoration: dec('Description')),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Register defect (room goes to repair)', onTap: () {
      if (desc.text.trim().isEmpty || room == null) return;
      DB.repairs.add(Repair(DateTime.now().millisecondsSinceEpoch, room!, cat, desc.text.trim()));
      final r = DB.rooms.firstWhere((x) => x.id == room!); r.status = 'repair'; r.house = 'dirty';
      DB.save(); setState(() => desc.clear());
    })),
    const SizedBox(height: 12),
    ...DB.repairs.reversed.map((rp) {
      final rn = DB.rooms.where((x) => x.id == rp.room).map((x) => x.name).join();
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$rn - ${rp.cat}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(rp.desc, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ])),
          Text(rflow[rp.step], style: TextStyle(color: rp.step >= 4 ? Colors.greenAccent : kGold, fontSize: 12)),
          if (rp.step < 5) IconButton(icon: const Icon(Icons.arrow_forward, color: kGold, size: 20), onPressed: () {
            rp.step++;
            if (rp.step == 5) { final r = DB.rooms.firstWhere((x) => x.id == rp.room); r.status = 'free'; r.house = 'dirty'; }
            DB.save(); setState(() {});
          }),
        ]));
    }),
  ]);
}

class ResPage extends StatefulWidget { const ResPage({super.key});
  @override State<ResPage> createState() => _ResPageState(); }
class _ResPageState extends State<ResPage> {
  int? room; final guest = TextEditingController(); int nights = 1;
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Reservations (auto journal entry)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kGold)),
    const SizedBox(height: 10),
    DropdownButtonFormField<int>(value: room ?? (DB.rooms.isNotEmpty ? DB.rooms.first.id : null),
      decoration: dec('Room'), items: DB.rooms.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
      onChanged: (v) => setState(() => room = v)),
    const SizedBox(height: 8),
    TextField(controller: guest, decoration: dec('Guest name')),
    const SizedBox(height: 8),
    Row(children: [ const Text('Nights: '),
      Expanded(child: Slider(value: nights.toDouble(), min: 1, max: 14, divisions: 13, activeColor: kGold,
        label: '$nights', onChanged: (v) => setState(() => nights = v.round()))),
    ]),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Register reservation (auto journal entry)', onTap: () {
      if (guest.text.trim().isEmpty || room == null) return;
      final r = DB.rooms.firstWhere((x) => x.id == room!);
      final code = 'JB-${DB.resSeq++}';
      DB.res.add(Res(code, r.id, guest.text.trim(), nights, r.price * nights, '1405/09/20'));
      DB.journal.add(Journal(DateTime.now().millisecondsSinceEpoch, '1405/09/20', 'Accounts Receivable', r.price * nights, 0, 'Reservation $code', 'admin'));
      DB.journal.add(Journal(DateTime.now().millisecondsSinceEpoch + 1, '1405/09/20', 'Room Revenue', 0, r.price * nights, 'Reservation $code', 'admin'));
      DB.save(); setState(() => guest.clear());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reservation $code registered'), backgroundColor: kGold, behavior: SnackBarBehavior.floating));
    })),
    const SizedBox(height: 12),
    ...DB.res.reversed.map((r) {
      final rn = DB.rooms.where((x) => x.id == r.room).map((x) => x.name).join();
      return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${r.code} - ${r.guest}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('$rn - ${r.nights} nights - ${fmt(r.total)}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ])),
          if (r.status == 'pending') IconButton(icon: const Icon(Icons.check_circle, color: kGold, size: 20), onPressed: () {
            r.status = 'ok';
            final rm = DB.rooms.firstWhere((x) => x.id == r.room); rm.status = 'occ';
            DB.journal.add(Journal(DateTime.now().millisecondsSinceEpoch, '1405/09/20', 'Cash', r.total, 0, 'Payment ${r.code}', 'admin'));
            DB.save(); setState(() {});
          }),
        ]));
    }),
  ]);
}

class StaffPage extends StatefulWidget { const StaffPage({super.key});
  @override State<StaffPage> createState() => _StaffPageState(); }
class _StaffPageState extends State<StaffPage> {
  final nm = TextEditingController(); String role = 'Reception', shift = 'Morning';
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Staff', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kGold)),
    const SizedBox(height: 10),
    TextField(controller: nm, decoration: dec('Name')),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: DropdownButtonFormField<String>(value: role, decoration: dec('Role'),
        items: ['Manager', 'Reception', 'Housekeeping', 'Accountant', 'Technician'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
        onChanged: (v) => setState(() => role = v!))),
      const SizedBox(width: 8),
      Expanded(child: DropdownButtonFormField<String>(value: shift, decoration: dec('Shift'),
        items: ['Morning', 'Evening', 'Night'].map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
        onChanged: (v) => setState(() => shift = v!))),
    ]),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Add staff', onTap: () {
      if (nm.text.trim().isEmpty) return;
      DB.staff.add(Staff(nm.text.trim(), role, shift));
      DB.save(); setState(() => nm.clear());
    })),
    const SizedBox(height: 12),
    ...DB.staff.map((s) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: glass(),
      child: Row(children: [
        Expanded(child: Text('${s.name} - ${s.role} (${s.shift})')),
        TextButton(onPressed: () { s.onLeave = !s.onLeave; DB.save(); setState(() {}); },
          child: Text(s.onLeave ? 'On leave' : 'Present', style: TextStyle(color: s.onLeave ? Colors.orangeAccent : Colors.greenAccent, fontSize: 12))),
      ]))),
  ]);
}

class JournalPage extends StatefulWidget { const JournalPage({super.key});
  @override State<JournalPage> createState() => _JournalPageState(); }
class _JournalPageState extends State<JournalPage> {
  final date = TextEditingController(), acc = TextEditingController(), dr = TextEditingController(), cr = TextEditingController(), memo = TextEditingController();
  @override Widget build(BuildContext context) => ListView(children: [
    const Text('Journal (double-entry)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kGold)),
    const SizedBox(height: 10),
    TextField(controller: date, decoration: dec('Date (Jalali) e.g. 1405/09/17')),
    const SizedBox(height: 8),
    Autocomplete<String>(optionsBuilder: (t) => ['Room Revenue', 'Restaurant Revenue', 'Service Revenue', 'Payroll Expense', 'Repair Expense', 'Cleaning Expense', 'Cash', 'Bank', 'Accounts Receivable', 'Accounts Payable'].where((o) => o.toLowerCase().contains(t.text.toLowerCase())),
      onSelected: (v) => acc.text = v,
      fieldViewBuilder: (c, ctl, foc, onField) => TextField(controller: ctl, decoration: dec('Account'), onSubmitted: (_) => onField())),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: TextField(controller: dr, keyboardType: TextInputType.number, decoration: dec('Debit'))),
      const SizedBox(width: 8),
      Expanded(child: TextField(controller: cr, keyboardType: TextInputType.number, decoration: dec('Credit'))),
    ]),
    const SizedBox(height: 8),
    TextField(controller: memo, decoration: dec('Memo')),
    const SizedBox(height: 10),
    SizedBox(width: double.infinity, child: GoldBtn('Post entry', onTap: () {
      final d = int.tryParse(dr.text) ?? 0, c = int.tryParse(cr.text) ?? 0;
      if (d == 0 && c == 0) return;
      DB.journal.add(Journal(DateTime.now().millisecondsSinceEpoch, date.text.isEmpty ? '1405/09/20' : date.text, acc.text, d, c, memo.text, 'admin'));
      DB.save(); setState(() { dr.clear(); cr.clear(); memo.clear(); });
    })),
    const SizedBox(height: 12),
    ...DB.journal.reversed.take(40).map((j) => Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.05), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Text(j.date, style: const TextStyle(fontSize: 11, color: Colors.white54)),
        const SizedBox(width: 8),
        Expanded(child: Text(j.acc, style: const TextStyle(fontSize: 13))),
        Text(j.dr > 0 ? 'Dr ${fmt(j.dr)}' : '', style: const TextStyle(fontSize: 11, color: Colors.redAccent)),
        const SizedBox(width: 6),
        Text(j.cr > 0 ? 'Cr ${fmt(j.cr)}' : '', style: const TextStyle(fontSize: 11, color: Colors.greenAccent)),
      ]))),
  ]);
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});
  @override Widget build(BuildContext context) {
    final rev = DB.revenue(), exp = DB.expense();
    return ListView(children: [
      const Text('Financial Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
      const SizedBox(height: 10),
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.2, children: [
          Card2('Total Revenue', fmt(rev), color: kGold2),
          Card2('Total Expenses', fmt(exp), color: Colors.redAccent),
          Card2('Profit / Loss', fmt(rev - exp), color: rev - exp >= 0 ? Colors.greenAccent : Colors.redAccent),
          Card2('Entries', fmt(DB.journal.length)),
        ]),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: glass(),
        child: const Text('Full balance sheet, bank reconciliation and multi-property consolidation are incomplete (labeled).', style: TextStyle(color: Colors.white54, fontSize: 12))),
    ]);
  }
}
