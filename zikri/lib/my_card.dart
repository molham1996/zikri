import 'package:flutter/material.dart';
import 'my_model.dart';

class MyCard extends StatefulWidget {
  final MyModel model;
  final Function(MyModel newModelData) onTap;
  MyCard({
    Key? key,
    required this.model,
    required this.onTap,
  }) : super(key: key);

  @override
  _MyCardState createState() => _MyCardState();
}

class _MyCardState extends State<MyCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Text(
            "${widget.model.name}",
          ),
          Text(
            "${widget.model.number}",
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                widget.model.number = widget.model.number! + 1;
              });
              widget.onTap(widget.model);
            },
            child: Text("+"),
          ),
        ],
      ),
    );
  }
}
