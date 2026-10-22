import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const BillBrawl());
const cs = [Color(0xFFFF5D62),Color(0xFF4189FF),Color(0xFF28B981),Color(0xFFFFBD35),Color(0xFF9864ED),Color(0xFF20BFD0),Color(0xFFFA5D9C),Color(0xFF565CE8),Color(0xFFFF8B43),Color(0xFF159E99),Color(0xFFA6C936),Color(0xFF64748B)];
const names = ['RED','BLUE','GREEN','YELLOW','PURPLE','CYAN','PINK','INDIGO','ORANGE','TEAL','LIME','SLATE'];
const games = ['Equal Split','Random Split','Roulette','Number Spin','Tap Battle'];
String cash(int n) => '₹' + n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => m[1]! + ',');

class BillBrawl extends StatelessWidget {
  const BillBrawl({super.key});
  @override Widget build(BuildContext c) => MaterialApp(
    title:'BillBrawl', debugShowCheckedModeBanner:false,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF4189FF)),scaffoldBackgroundColor:const Color(0xFFFFF8EF)),
    home:const Home(),
  );
}
class Home extends StatefulWidget {
  const Home({super.key});
  @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home> {
  int bill=2400, page=0;
  final ctl=TextEditingController(text:'2400');
  List<int> players=[0,1,2,3];
  List<String> history=[];
  @override void initState(){super.initState(); _load();}
  @override void dispose(){ctl.dispose();super.dispose();}
  Future<void> _load() async {final p=await SharedPreferences.getInstance();if(mounted)setState(()=>history=p.getStringList('history')??[]);}
  Future<void> _save(String s) async {history.insert(0,DateTime.now().toString().substring(0,16)+' · '+s);if(history.length>50)history=history.take(50).toList();final p=await SharedPreferences.getInstance();await p.setStringList('history',history);if(mounted)setState((){});}
  Future<void> _editBill() async {
    ctl.text=bill.toString();
    final n=await showDialog<int>(context:context,builder:(c)=>AlertDialog(title:const Text('Set the bill'),content:TextField(controller:ctl,keyboardType:TextInputType.number,decoration:const InputDecoration(prefixText:'₹ ')),actions:[
      TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),
      FilledButton(onPressed:(){final v=int.tryParse(ctl.text);if(v!=null&&v>0&&v<=10000000)Navigator.pop(c,v);},child:const Text('Save'))
    ]));
    if(n!=null)setState(()=>bill=n);
  }
  Future<void> _editPlayers() async {
    final draft=List<int>.from(players);
    final out=await showModalBottomSheet<List<int>>(context:context,showDragHandle:true,isScrollControlled:true,builder:(c)=>StatefulBuilder(builder:(c,upd)=>SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Choose 2–12 colours',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:4,children:List.generate(12,(i)=>InkWell(onTap:()=>upd((){if(draft.contains(i)){if(draft.length>2)draft.remove(i);}else if(draft.length<12)draft.add(i);}),child:Container(margin:const EdgeInsets.all(4),decoration:BoxDecoration(color:draft.contains(i)?const Color(0xFFFFE6A3):Colors.white,borderRadius:BorderRadius.circular(12)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[CircleAvatar(backgroundColor:cs[i],child:Text((i+1).toString(),style:const TextStyle(color:Colors.white))),Text(names[i],style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold))]))))),
      FilledButton(onPressed:()=>Navigator.pop(c,draft),child:const Text('Save players'))
    ])))));
    if(out!=null)setState(()=>players=out);
  }
  Future<void> _launch(String g) async {
    final s=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>Play(mode:g,bill:bill,players:List<int>.from(players))));
    if(s!=null)await _save(s);
  }
  @override Widget build(BuildContext c)=>Scaffold(
    body:SafeArea(child:page==0?ListView(padding:const EdgeInsets.all(18),children:[
      const Text('🎲 BillBrawl',style:TextStyle(fontSize:30,fontWeight:FontWeight.w900)),
      const Text('Friends, bills & friendly chaos'),
      const SizedBox(height:20),
      Card(color:const Color(0xFFFFE6A3),child:ListTile(title:const Text('TOTAL BILL'),subtitle:const Text('Tap to edit'),trailing:Text(cash(bill),style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),onTap:_editBill)),
      OutlinedButton.icon(onPressed:_editPlayers,icon:const Icon(Icons.groups),label:Text('Players: '+players.length.toString()+' · Change colours')),
      Wrap(spacing:5,children:players.map((i)=>Chip(avatar:CircleAvatar(backgroundColor:cs[i],radius:9),label:Text(names[i]))).toList()),
      const SizedBox(height:14),const Text('PICK YOUR BRAWL',style:TextStyle(fontWeight:FontWeight.w900)),
      ...List.generate(games.length,(i)=>Card(color:Colors.white,child:ListTile(leading:CircleAvatar(backgroundColor:cs[i],child:Icon([Icons.call_split,Icons.shuffle,Icons.casino,Icons.pin,Icons.touch_app][i],color:Colors.white)),title:Text(games[i],style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text(['Equal share for everyone','Randomise each share','Spin to choose who pays all','Draw a number to choose payer','Two players tap; slower side pays'][i]),trailing:const Icon(Icons.chevron_right),onTap:()=>_launch(games[i])))),
    ]):ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Game history',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900)),
      if(history.isEmpty)const Text('No games yet. Start your first brawl!'),
      ...history.map((s)=>Card(color:Colors.white,child:ListTile(leading:const Icon(Icons.receipt_long),title:Text(s,style:const TextStyle(fontSize:13))))),
      if(history.isNotEmpty)TextButton(onPressed:()async{final p=await SharedPreferences.getInstance();await p.remove('history');setState(()=>history.clear());},child:const Text('Clear history')),
    ])),
    bottomNavigationBar:NavigationBar(selectedIndex:page,onDestinationSelected:(i)=>setState(()=>page=i),destinations:const [NavigationDestination(icon:Icon(Icons.home),label:'Home'),NavigationDestination(icon:Icon(Icons.history),label:'History')]),
  );
}
class Play extends StatefulWidget {
  final String mode;final int bill;final List<int> players;
  const Play({super.key,required this.mode,required this.bill,required this.players});
  @override State<Play> createState()=>_PlayState();
}
class _PlayState extends State<Play>{
  final rng=Random();int? payer;bool busy=false,done=false,started=false;List<int> shares=[];int secs=15,a=0,b=0;Timer? timer;
  @override void initState(){super.initState();if(widget.mode=='Equal Split'||widget.mode=='Random Split')_shares();}
  @override void dispose(){timer?.cancel();super.dispose();}
  void _shares(){final n=widget.players.length;if(widget.mode=='Equal Split'){final q=widget.bill~/n,r=widget.bill%n;shares=List.generate(n,(i)=>q+(i<r?1:0));}else{final w=List.generate(n,(_)=>rng.nextInt(100)+1);final sum=w.reduce((x,y)=>x+y);shares=w.map((x)=>widget.bill*x~/sum).toList();for(int i=0;shares.fold<int>(0,(x,y)=>x+y)<widget.bill;i++)shares[i%n]++;}}
  Future<void> _draw()async{if(busy||done)return;setState(()=>busy=true);final v=widget.players[rng.nextInt(widget.players.length)];await Future.delayed(const Duration(milliseconds:1800));if(mounted)setState(() { payer=v; busy=false; done=true; });}
  void _start(){if(started||done)return;setState(()=>started=true);timer=Timer.periodic(const Duration(seconds:1),(t){if(secs<=1){t.cancel();final lose=a==b?widget.players[rng.nextInt(2)]:(a>b?widget.players[1]:widget.players[0]);setState(() { secs=0; payer=lose; done=true; });}else{setState(()=>secs--);}});}
  void _tap(bool left){if(!started||done)return;setState(() { if (left) { a++; } else { b++; } });}
  @override Widget build(BuildContext c){
    final split=widget.mode=='Equal Split'||widget.mode=='Random Split';final battle=widget.mode=='Tap Battle';
    return Scaffold(appBar:AppBar(title:Text(widget.mode)),body:ListView(padding:const EdgeInsets.all(18),children:[
      if(split)...[
        Text('Total '+cash(widget.bill),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),
        ...List.generate(widget.players.length,(i)=>Card(color:Colors.white,child:ListTile(leading:CircleAvatar(backgroundColor:cs[widget.players[i]],child:Text((widget.players[i]+1).toString(),style:const TextStyle(color:Colors.white))),title:Text(names[widget.players[i]]),trailing:Text(cash(shares[i]),style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900))))),
        FilledButton(onPressed:()=>setState(_shares),child:Text(widget.mode=='Random Split'?'Randomise again':'Recalculate')),
        OutlinedButton(onPressed:()=>Navigator.pop(c,widget.mode+' · '+cash(widget.bill)),child:const Text('Save result & home')),
      ]else if(!done)...[
        Text(battle?'Fast fingers win!':widget.mode=='Roulette'?'One colour. One bill.':'Spin the number.',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
        const SizedBox(height:14),
        if(!battle)...[
          Center(child:Container(width:230,height:230,decoration:BoxDecoration(shape:BoxShape.circle,gradient:SweepGradient(colors:widget.players.map((i)=>cs[i]).toList()),border:Border.all(color:Colors.white,width:7)),child:Center(child:CircleAvatar(radius:38,backgroundColor:Colors.white,child:Text(widget.mode=='Roulette'?'🎯':'?',style:const TextStyle(fontSize:34)))))),
          const SizedBox(height:20),FilledButton(onPressed:busy?null:_draw,child:Text(busy?'Choosing...':widget.mode=='Roulette'?'Spin wheel':'Spin numbers'))
        ]else...[
          Text('Time left: 00:'+secs.toString().padLeft(2,'0'),textAlign:TextAlign.center,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),
          Row(children:[Expanded(child:_zone(widget.players[0],true,a)),const SizedBox(width:8),Expanded(child:_zone(widget.players[1],false,b))]),
          if(!started)FilledButton(onPressed:_start,child:const Text('Start battle')),
        ],
      ]else...[
        const Text('THE BILL GOES TO',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.w900)),
        const SizedBox(height:16),Center(child:CircleAvatar(radius:64,backgroundColor:cs[payer!],child:Text((payer!+1).toString(),style:const TextStyle(color:Colors.white,fontSize:42,fontWeight:FontWeight.w900)))),
        const SizedBox(height:10),Text(names[payer!],textAlign:TextAlign.center,style:TextStyle(fontSize:30,fontWeight:FontWeight.w900,color:cs[payer!])),
        const Text('pays the full bill!',textAlign:TextAlign.center),Text(cash(widget.bill),textAlign:TextAlign.center,style:const TextStyle(fontSize:36,fontWeight:FontWeight.w900)),
        FilledButton(onPressed:()=>Navigator.pop(c,widget.mode+' · '+names[payer!]+' pays '+cash(widget.bill)),child:const Text('Save result & home')),
        OutlinedButton(onPressed:()=>setState(() { busy=false; done=false; payer=null; started=false; secs=15; a=0; b=0; }),child:const Text('Play again')),
      ],
    ]));
  }
  Widget _zone(int id,bool left,int taps)=>SizedBox(height:185,child:Material(color:cs[id],borderRadius:BorderRadius.circular(18),child:InkWell(onTap:()=>_tap(left),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(names[id],style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),const Icon(Icons.touch_app,size:42,color:Colors.white),const Text('TAP!',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),Text(taps.toString()+' taps',style:const TextStyle(color:Colors.white))]))));
}
