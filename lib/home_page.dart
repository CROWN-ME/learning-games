import 'package:flutter/material.dart';
import 'package:super_mario/components/button.dart';
import 'package:super_mario/components/jumping_mario.dart';
import 'package:super_mario/components/mushroom.dart';
import 'dart:async';
import 'components/mario.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static double marioX = 0;
  static double marioY = 1;
  double marioSize = 50;
  double mushroomX = 0.5;
  double mushroomY = 1;
  double time = 0;
  double height = 0;
  double initialHeight = marioY;
  String direction = "right";
  bool midrun = false;
  bool midjump = false;

  void checkIfAteMushroom() {
    if ((marioX - mushroomX).abs() < 0.05 && (marioY - mushroomY).abs() < 0.05) {
      setState(() {
        mushroomX = 2;
        marioSize = 100;
      });
    }
  }

  void preJump() {
    time = 0;
    initialHeight = marioY;
  }

  void jump() {

    // this first if statement disables double jump
   if (midjump == false) {
     midjump = true;
     preJump();
     Timer.periodic(Duration(milliseconds: 50), (timer) {
       time += 0.05;
       height = -4.9 * time * time + 5 * time;

       if (initialHeight - height > 1) {
         midjump = false;
         setState(() {
           marioY = 1;
         });
         timer.cancel();
       } else {
         setState(() {
           marioY = initialHeight - height;
         });
       }
     });
   }
  }

  void moveLeft() {
    direction = "left";
    checkIfAteMushroom();

    Timer.periodic(Duration(milliseconds: 50), (timer) {
      checkIfAteMushroom();
      if (Button().userIsHoldingButton() == true && marioX - 0.02 > -1) {
        setState(() {
          marioX -= 0.02;
          midrun = !midrun;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void moveRight() {
    direction = "right";
    checkIfAteMushroom();

    Timer.periodic(Duration(milliseconds: 50), (timer) {
      checkIfAteMushroom();
      if (Button().userIsHoldingButton() == true && marioX + 0.02 < 1) {
        setState(() {
          marioX += 0.02;
          midrun = !midrun;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          //upper space or sky
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                Container(
                  color: Colors.blue,
                  child: AnimatedContainer(
                      alignment: Alignment(marioX, marioY),
                      duration: Duration(milliseconds: 0),
                      child: midjump ? JumpingMario(
                        direction: direction,
                        size: marioSize,
                      ) :
                      Mario(
                        direction: direction,
                        midrun: midrun,
                        size: marioSize,
                      )
                  ),
                ),

                //mushroom
                Container(
                    alignment: Alignment(mushroomX, mushroomY),
                    child: Mushroom(),
                ),

                //mario header
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [Text("MARIO"),
                          SizedBox(height: 10),
                          Text("00000")],
                      ),
                      Column(
                        children: [Text("WORLD"),
                          SizedBox(height: 10),
                          Text("1-1")],
                      ),
                      Column(
                        children: [Text("TIME"),
                          SizedBox(height: 10),
                          Text("9999")],
                      ),
                    ]
                  ),
                )
              ],
            )
          ),

          // ground
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.brown,

              //controls
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Button(
                      function: moveLeft,
                      child: Icon(Icons.arrow_back, color: Colors.white)),
                  Button(
                    function: jump,
                    child: Icon(Icons.arrow_upward, color: Colors.white),
                  ),
                  Button(
                      function: moveRight,
                      child: Icon(Icons.arrow_forward, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
