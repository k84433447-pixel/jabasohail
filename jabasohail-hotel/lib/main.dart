// JabaSohail Tourism - public app (navy/gold, RTL Persian)
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' hide TextDirection;

void main() => runApp(const JabaSohailTourismApp());

const kNavy = Color(0xFF0A1128);
const kNavy2 = Color(0xFF101A3D);
const kGold = Color(0xFFE8C46A);
const kGold2 = Color(0xFFF6E3A1);
const kCentralUrl = String.fromEnvironment('CENTRAL_URL', defaultValue: 'http://10.0.2.2:5002');

class JabaSohailTourismApp extends StatelessWidget {
  const JabaSohailTourismApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JabaSohail Tourism',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Vazirmatn',
        scaffoldBackgroundColor: kNavy,
        colorScheme: ColorScheme.dark(primary: kGold, secondary: kGold2, surface: kNavy2),
        appBarTheme: const AppBarTheme(backgroundColor: kNavy2, foregroundColor: kGold),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomePage(),
    );
  }
}

class Hotel {
  final int id; final String name, city, kind; final int star;
  final int? minPrice; final int freeRooms; final List<Map> rooms;
  Hotel(this.id, this.name, this.city, this.kind, this.star, this.minPrice, this.freeRooms, this.rooms);
  factory Hotel.fromJson(Map j) => Hotel(
    (j['source_id'] ?? j['id'] ?? 0) as int, (j['name'] ?? '') as String, (j['city'] ?? '') as String,
    (j['kind'] ?? 'hotel') as String, (j['star'] ?? 5) as int, j['min_price'] as int?, (j['free_rooms'] ?? 0) as int,
    List<Map>.from(j['rooms'] ?? []));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  List<Hotel> hotels = [];
  List<Map> myRes = [];
  String? cityFilter, kindFilter;
  bool loading = true;
  final nameCtrl = TextEditingController(), phoneCtrl = TextEditingController();
  Hotel? selHotel; Map? selRoom; int nights = 1;

  @override
  void initState() { super.initState(); _load(); _fetch(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() => myRes = (p.getStringList('res') ?? []).map((s) => jsonDecode(s) as Map).toList());
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('res', myRes.map((r) => jsonEncode(r)).toList());
  }
  Future<void> _fetch() async {
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse('$kCentralUrl/public/hotels')).timeout(const Duration(seconds: 6));
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
      setState(() => hotels = data.map((j) => Hotel.fromJson(j)).toList());
    } catch (_) {
      hotels = [
        Hotel(1, 'JabaSohail Kish Hotel', 'Kish', 'Hotel', 5, 1800000, 3, [
          {'name': 'Golden Single Room', 'price': 1800000, 'free': true},
          {'name': 'Blue-Night Double Suite', 'price': 3200000, 'free': true},
        ]),
        Hotel(2, 'Seil Eco-Lodge', 'Tehran', 'Eco-Lodge', 3, 600000, 2, [
          {'name': 'Traditional Double', 'price': 1200000, 'free': true},
        ]),
        Hotel(3, 'Blue-Sky Aparthotel', 'Mashhad', 'Aparthotel', 4, 2200000, 2, [
          {'name': 'One-Bedroom Suite', 'price': 2200000, 'free': true},
        ]),
      ];
    }
    setState(() => loading = false);
  }

  String fmt(n) => NumberFormat.decimalPattern('fa').format(n);

  void toast(String m) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(m, textAlign: TextAlign.center),
      backgroundColor: kGold, behavior: SnackBarBehavior.floating));

  InputDecoration dec(String h) => InputDecoration(
    labelText: h, labelStyle: const TextStyle(color: Colors.white70),
    filled: true, fillColor: kNavy2,
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0x59E8C46A))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGold, width: 2)));

  Decoration glass() => BoxDecoration(
    color: Colors.white.withOpacity(.06),
    border: Border.all(color: const Color(0x59E8C46A)),
    borderRadius: BorderRadius.circular(18));

  @override
  Widget build(BuildContext context) {
    final cities = hotels.map((h) => h.city).toSet().toList();
    final list = hotels.where((h) =>
      (cityFilter == null || h.city == cityFilter) &&
      (kindFilter == null || h.kind == kindFilter)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('JabaSohail - Tourism')),
      body: RefreshIndicator(
        onRefresh: _fetch,
        color: kGold,
        child: IndexedStack(index: tab, children: [
          ListView(padding: const EdgeInsets.all(12), children: [
            Container(padding: const EdgeInsets.all(20), decoration: glass(),
              child: const Column(children: [
                Text('Stay beautiful as night and gold', style: TextStyle(fontSize: 20)),
                Text('JabaSohail Tourism', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kGold)),
              ])),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: DropdownButtonFormField<String>(
                value: cityFilter, decoration: dec('All cities'),
                items: [null, ...cities].map((c) => DropdownMenuItem(value: c, child: Text(c ?? 'All cities'))).toList(),
                onChanged: (v) => setState(() => cityFilter = v))),
              const SizedBox(width: 10),
              Expanded(child: DropdownButtonFormField<String>(
                value: kindFilter, decoration: dec('All types'),
                items: [null, 'Hotel', 'Eco-Lodge', 'Aparthotel']
                  .map((k) => DropdownMenuItem(value: k, child: Text(k ?? 'All types'))).toList(),
                onChanged: (v) => setState(() => kindFilter = v))),
            ]),
            const SizedBox(height: 14),
            if (loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: kGold)))
            else if (list.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No hotels found', style: TextStyle(color: Colors.white54))))
            else ...list.map((h) => Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: glass(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(h.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                  Text('*' * h.star, style: const TextStyle(color: kGold)),
                ]),
                Text('${h.city} - ${h.kind} - ${h.freeRooms} free rooms',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
                if (h.minPrice != null)
                  Text('From ${fmt(h.minPrice)} Toman / night',
                    style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy),
                  onPressed: () { setState(() { selHotel = h; selRoom = null; tab = 1; }); },
                  child: const Text('Reserve a room', style: TextStyle(fontWeight: FontWeight.bold)))),
              ]))),
          ]),
          // Booking tab
          ListView(padding: const EdgeInsets.all(12), children: [
            const Text('Reserve a room', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(16), decoration: glass(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                DropdownButtonFormField<Hotel>(
                  value: selHotel, isExpanded: true, decoration: dec('Hotel'),
                  items: hotels.map((h) => DropdownMenuItem(value: h, child: Text(h.name))).toList(),
                  onChanged: (v) => setState(() { selHotel = v; selRoom = null; })),
                const SizedBox(height: 12),
                DropdownButtonFormField<Map>(
                  value: selRoom, isExpanded: true, decoration: dec('Room'),
                  items: ((selHotel?.rooms ?? []).where((r) => r['free'] == true).toList())
                    .map((r) => DropdownMenuItem(value: r, child: Text('${r['name']} - ${fmt(r['price'])}'))).toList(),
                  onChanged: (v) => setState(() => selRoom = v)),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: dec('Full name')),
                const SizedBox(height: 12),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: dec('Mobile')),
                const SizedBox(height: 12),
                Row(children: [
                  const Text('Nights:'),
                  Expanded(child: Slider(value: nights.toDouble(), min: 1, max: 14, divisions: 13, activeColor: kGold,
                    label: '$nights', onChanged: (v) => setState(() => nights = v.round()))),
                  Text('$nights', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 17)),
                ]),
                Container(padding: const EdgeInsets.all(12), alignment: Alignment.center,
                  decoration: BoxDecoration(border: Border.all(color: kGold.withOpacity(.4)), borderRadius: BorderRadius.circular(12)),
                  child: Text('Total: ${fmt((selRoom?['price'] ?? 0) * nights)} Toman',
                    style: const TextStyle(fontSize: 16, color: kGold2, fontWeight: FontWeight.bold))),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () {
                    if (selHotel == null || selRoom == null || nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                      toast('Please fill all fields'); return;
                    }
                    final code = 'JB-${1000 + (DateTime.now().millisecondsSinceEpoch % 9000)}';
                    myRes.add({'code': code, 'hotel': selHotel!.name, 'room': selRoom!['name'],
                      'name': nameCtrl.text, 'phone': phoneCtrl.text, 'nights': nights,
                      'total': (selRoom!['price'] as int) * nights, 'status': 'pending'});
                    _save(); toast('Reservation successful! Code: $code');
                    setState(() { nameCtrl.clear(); phoneCtrl.clear(); tab = 2; });
                  },
                  child: const Text('Pay and reserve (demo)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)))),
              ])),
          ]),
          // Track tab
          ListView(padding: const EdgeInsets.all(12), children: [
            const Text('Track reservation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGold)),
            const SizedBox(height: 12),
            if (myRes.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No reservations yet', style: TextStyle(color: Colors.white54))))
            else ...myRes.reversed.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: glass(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('${r['code']}', style: const TextStyle(fontWeight: FontWeight.bold, color: kGold)),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: (r['status'] == 'ok' ? Colors.green : r['status'] == 'cancel' ? Colors.red : Colors.orange).withOpacity(.25),
                      borderRadius: BorderRadius.circular(99)),
                    child: Text(r['status'] == 'ok' ? 'Approved' : r['status'] == 'cancel' ? 'Cancelled' : 'Pending',
                      style: const TextStyle(fontSize: 12))),
                ]),
                Text('${r['hotel']} - ${r['room']}'),
                Text('${r['nights']} nights - ${fmt(r['total'])} Toman',
                  style: const TextStyle(color: kGold, fontSize: 13)),
                if (r['status'] != 'cancel') TextButton(
                  onPressed: () { setState(() => r['status'] = 'cancel'); _save(); toast('Reservation cancelled'); },
                  child: const Text('Cancel reservation', style: TextStyle(color: Colors.redAccent, fontSize: 12))),
              ]))),
          ]),
        ]),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: kNavy2, selectedItemColor: kGold, unselectedItemColor: Colors.white54,
        currentIndex: tab, onTap: (i) => setState(() => tab = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.hotel), label: 'Hotels'),
          BottomNavigationBarItem(icon: Icon(Icons.book_online), label: 'Book'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Track'),
        ]),
    );
  }
}
