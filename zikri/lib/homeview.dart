import 'package:flutter/material.dart';

import 'my_card.dart';
import 'my_model.dart';

class MyHomePage extends StatelessWidget {
  final List<MyModel> allUsers = [
    MyModel(
      id: 0,
      name: "ديما",
      number: 0,
    ),
    MyModel(
      id: 1,
      name: "شيماء",
      number: 0,
    ),
    MyModel(
      id: 2,
      name: "شهد",
      number: 0,
    ),
    MyModel(
      id: 3,
      name: "ندي",
      number: 0,
    ),
  ];

  MyHomePage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("test"),
      ),
      body: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 150,
        ),
        itemCount: allUsers.length,
        itemBuilder: (context, i) => MyCard(
          model: allUsers[i],
          onTap: (MyModel newUserData) {
            /// do whatever you want with new data recieved after clicked and user number added one more
          },
        ),
      ),
    );
  }
}
