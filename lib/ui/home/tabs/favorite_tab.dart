import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/ui/widgets/event_card.dart';
import 'package:flutter/material.dart';

import '../../../data/firebase/events_firestore_service.dart';
import '../../../data/models/event.dart';

class FavoriteTab extends StatefulWidget {
  const FavoriteTab({super.key});

  @override
  State<FavoriteTab> createState() => _FavoriteTabState();
}

class _FavoriteTabState extends State<FavoriteTab> {

  String query = "";
  Timer? timer ;

  @override
  Widget build(BuildContext context) {
    return  SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextFormField(
              onChanged: (input){
                if(timer != null) {
                  timer?.cancel();
                }
                timer = Timer(Duration(milliseconds: 500), (){
                  setState(() {
                    query = input;
                  });
                });
              },
              decoration: InputDecoration(
                hint: Text("search for events .."),
                prefixIcon: Icon(Icons.search)
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Event>>(
              stream: EventsFirestoreService.getFavoriteEventStream(query),
              builder: (context, snapshot) {
                if (snapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else {
                  var data =
                      snapshot.data?.docs.map((e) => e.data()).toList() ?? [];
                  if (data.isEmpty) {
                    return Center(child: Text("No Events Available"));
                  } else {
                    return ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemBuilder: (_, index) => EventCard(event: data[index]),
                      separatorBuilder: (_, _) => SizedBox(height: 16),
                      itemCount: data.length,
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
