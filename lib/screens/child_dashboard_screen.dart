import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/task/task_bloc.dart';
import '../blocs/task/task_event.dart';
import '../blocs/task/task_state.dart';
import '../blocs/child/child_bloc.dart';
import '../blocs/child/child_event.dart';
import '../blocs/child/child_state.dart';
import '../repositories/task_repository.dart';
import '../repositories/child_repository.dart';
import '../models/task.dart';
import '../screens/star_catch_game.dart';

class ChildDashboardScreen extends StatelessWidget {
  final String childId;

  const ChildDashboardScreen({super.key, required this.childId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TaskBloc(
            taskRepository: TaskRepository(childId: childId),
          )..add(LoadTasks(childId)),
        ),
        BlocProvider(
          create: (context) => ChildBloc(
            childRepository: ChildRepository(),
          )..add(LoadChildProfile(childId)),
        ),
      ],
      child: const _ChildDashboardView(),
    );
  }
}

class _ChildDashboardView extends StatefulWidget {
  const _ChildDashboardView();

  @override
  State<_ChildDashboardView> createState() => _ChildDashboardViewState();
}

class _ChildDashboardViewState extends State<_ChildDashboardView> {
  Timer? _backButtonTimer;
  bool _isBackButtonEnabled = false;
  int _remainingSeconds = 0;

  @override
  void dispose() {
    _backButtonTimer?.cancel();
    super.dispose();
  }

  // Calculate back button unlock time based on percentage
  int _calculateUnlockTime(int earnedPoints, int totalPoints) {
    if (totalPoints == 0) return 0;
    
    final percentage = (earnedPoints / totalPoints * 100).round();
    
    // Formula: Higher percentage = longer unlock time
    // 0-10%: 30 seconds
    // 11-25%: 60 seconds
    // 26-50%: 120 seconds (2 minutes)
    // 51-75%: 180 seconds (3 minutes)
    // 76-100%: 300 seconds (5 minutes)
    
    if (percentage <= 10) return 30;
    if (percentage <= 25) return 60;
    if (percentage <= 50) return 120;
    if (percentage <= 75) return 180;
    return 300;
  }

  void _enableBackButtonTemporarily(int earnedPoints, int totalPoints) {
    // Cancel existing timer
    _backButtonTimer?.cancel();
    
    final unlockSeconds = _calculateUnlockTime(earnedPoints, totalPoints);
    
    if (unlockSeconds > 0) {
      setState(() {
        _isBackButtonEnabled = true;
        _remainingSeconds = unlockSeconds;
      });

      // Start countdown timer
      _backButtonTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _remainingSeconds--;
          
          if (_remainingSeconds <= 0) {
            _isBackButtonEnabled = false;
            timer.cancel();
          }
        });
      });
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  // Widget build(BuildContext context) {
  //   return BlocBuilder<ChildBloc, ChildState>(
  //     builder: (context, childState) {
  //       return BlocBuilder<TaskBloc, TaskState>(
  //         builder: (context, taskState) {
  //           int earnedPoints = 0;
  //           int totalPoints = 0;
  //           String childName = '';

  //           if (childState is ChildLoaded) {
  //             earnedPoints = childState.profile.rewardPoints;
  //             childName = childState.profile.name;
  //           }

  //           if (taskState is TaskLoaded) {
  //             // Calculate total possible points
  //             for (var task in taskState.tasks) {
  //               totalPoints += task.priority.points;
  //             }
  //           }

  //           // Calculate percentage
  //           final percentage = totalPoints > 0 
  //               ? (earnedPoints / totalPoints * 100).round() 
  //               : 0;

  //           return WillPopScope(
  //             onWillPop: () async {
  //               if (!_isBackButtonEnabled) {
  //                 ScaffoldMessenger.of(context).showSnackBar(
  //                   SnackBar(
  //                     content: Text(
  //                       '🔒 Back button is locked! Complete tasks to unlock.\n'
  //                       'Current progress: $percentage% ($earnedPoints/$totalPoints points)',
  //                       style: const TextStyle(fontSize: 16),
  //                     ),
  //                     backgroundColor: Colors.red.shade600,
  //                     duration: const Duration(seconds: 3),
  //                   ),
  //                 );
  //                 return false;
  //               }
  //               return true;
  //             },
  //             child: Scaffold(
  //               appBar: AppBar(
  //                 title: Text('Hi, $childName! 👋'),
  //                 backgroundColor: Colors.orange.shade600,
  //                 foregroundColor: Colors.white,
  //                 // automaticallyImplyLeading: _isBackButtonEnabled,
  //                 automaticallyImplyLeading: false,
  //                 actions: [
  //                   if (_isBackButtonEnabled && _remainingSeconds > 0)
  //                     Center(
  //                       child: Padding(
  //                         padding: const EdgeInsets.only(right: 16.0),
  //                         child: Container(
  //                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //                           decoration: BoxDecoration(
  //                             color: Colors.green,
  //                             borderRadius: BorderRadius.circular(20),
  //                           ),
  //                           child: Row(
  //                             mainAxisSize: MainAxisSize.min,
  //                             children: [
  //                               const Icon(Icons.lock_open, size: 16, color: Colors.white),
  //                               const SizedBox(width: 4),
  //                               Text(
  //                                 _formatTime(_remainingSeconds),
  //                                 style: const TextStyle(
  //                                   color: Colors.white,
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //               body: Container(
  //                 decoration: BoxDecoration(
  //                   gradient: LinearGradient(
  //                     begin: Alignment.topCenter,
  //                     end: Alignment.bottomCenter,
  //                     colors: [
  //                       Colors.orange.shade100,
  //                       Colors.yellow.shade100,
  //                       Colors.pink.shade50,
  //                     ],
  //                   ),
  //                 ),
  //                 child: Column(
  //                   children: [
  //                     // Points Display with Percentage
  //                     Container(
  //                       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), //
  //                       padding: const EdgeInsets.all(20),
  //                       decoration: BoxDecoration(
  //                         color: Colors.white,
  //                         borderRadius: BorderRadius.circular(20),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black.withOpacity(0.1),
  //                             blurRadius: 10,
  //                             offset: const Offset(0, 5),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         children: [
  //                           Row(
  //                             mainAxisAlignment: MainAxisAlignment.center,
  //                             children: [
  //                               const Icon(Icons.star, color: Colors.amber, size: 32), //
  //                               const SizedBox(width: 8), //
  //                               Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   const Text(
  //                                     'Your Points',
  //                                     style: TextStyle(
  //                                       fontSize: 14,//
  //                                       color: Colors.black54,
  //                                     ),
  //                                   ),
  //                                   Row(
  //                                     children: [
  //                                       Text(
  //                                         '$earnedPoints',
  //                                         style: const TextStyle(
  //                                           fontSize: 28, //
  //                                           fontWeight: FontWeight.bold,
  //                                           color: Colors.orange,
  //                                         ),
  //                                       ),
  //                                       Text(
  //                                         ' / $totalPoints',
  //                                         style: TextStyle(
  //                                           fontSize: 20,
  //                                           fontWeight: FontWeight.bold,
  //                                           color: Colors.grey.shade600,
  //                                         ),
  //                                       ),
  //                                     ],
  //                                   ),
  //                                 ],
  //                               ),
  //                             ],
  //                           ),
  //                           const SizedBox(height: 8),//
  //                           // Progress bar
  //                           ClipRRect(
  //                             borderRadius: BorderRadius.circular(10),
  //                             child: LinearProgressIndicator(
  //                               value: totalPoints > 0 ? earnedPoints / totalPoints : 0,
  //                               minHeight: 12,//
  //                               backgroundColor: Colors.grey.shade300,
  //                               valueColor: AlwaysStoppedAnimation<Color>(
  //                                 percentage >= 75 ? Colors.green :
  //                                 percentage >= 50 ? Colors.blue :
  //                                 percentage >= 25 ? Colors.orange :
  //                                 Colors.red,
  //                               ),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 8),//
  //                           Text(
  //                             '$percentage% Complete',
  //                             style: TextStyle(
  //                               fontSize: 14,
  //                               fontWeight: FontWeight.bold,
  //                               color: Colors.grey.shade700,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),

  //                     // Unlock Back Button Section
  //                     if (!_isBackButtonEnabled && earnedPoints > 0)
  //                       Container(
  //                         margin: const EdgeInsets.symmetric(horizontal: 20),
  //                         child: ElevatedButton.icon(
  //                           onPressed: () {
  //                             _enableBackButtonTemporarily(earnedPoints, totalPoints);
  //                             final unlockTime = _calculateUnlockTime(earnedPoints, totalPoints);
  //                             ScaffoldMessenger.of(context).showSnackBar(
  //                               SnackBar(
  //                                 content: Text(
  //                                   '🔓 Back button unlocked for ${_formatTime(unlockTime)}!',
  //                                   style: const TextStyle(fontSize: 8),//
  //                                 ),
  //                                 backgroundColor: Colors.green,
  //                                 duration: const Duration(seconds: 2),
  //                               ),
  //                             );
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             backgroundColor: Colors.green.shade600,
  //                             foregroundColor: Colors.white,
  //                             padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(15),
  //                             ),
  //                           ),
  //                           icon: const Icon(Icons.lock_open, size: 18),//
  //                           label: Text(
  //                             'Unlock Back Button ($percentage%)',
  //                             style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),//
  //                           ),
  //                         ),
  //                       ),

  //                     // Back Button Status
  //                     if (!_isBackButtonEnabled)
  //                       Container(
  //                         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), //
  //                         padding: const EdgeInsets.all(10),//
  //                         decoration: BoxDecoration(
  //                           color: Colors.red.shade100,
  //                           borderRadius: BorderRadius.circular(15),
  //                           border: Border.all(color: Colors.red.shade300, width: 2),
  //                         ),
  //                         child: Row(
  //                           children: [
  //                             Icon(Icons.lock, color: Colors.red.shade700),
  //                             const SizedBox(width: 10),
  //                             Expanded(
  //                               child: Text(
  //                                 'Back button locked by default. Complete tasks to unlock!',
  //                                 style: TextStyle(
  //                                   fontSize: 12,//
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.red.shade700,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       )
  //                     else
  //                       Container(
  //                         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), //
  //                         padding: const EdgeInsets.all(12),//
  //                         decoration: BoxDecoration(
  //                           color: Colors.green.shade100,
  //                           borderRadius: BorderRadius.circular(15),
  //                           border: Border.all(color: Colors.green.shade300, width: 2),
  //                         ),
  //                         child: Row(
  //                           children: [
  //                             Icon(Icons.lock_open, color: Colors.green.shade700),
  //                             const SizedBox(width: 10),
  //                             Expanded(
  //                               child: Text(
  //                                 'Back button unlocked for ${_formatTime(_remainingSeconds)}',
  //                                 style: TextStyle(
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.bold,
  //                                   color: Colors.green.shade700,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),

  //                     const SizedBox(height: 12),//

  //                     // Task List Header
  //                     Padding(
  //                       padding: const EdgeInsets.symmetric(horizontal: 20),
  //                       child: Row(
  //                         children: [
  //                           const Text(
  //                             'Your Tasks',
  //                             style: TextStyle(
  //                               fontSize: 24,
  //                               fontWeight: FontWeight.bold,
  //                             ),
  //                           ),
  //                           const Spacer(),
  //                           if (taskState is TaskLoaded)
  //                             Chip(
  //                               label: Text('${taskState.tasks.where((t) => !t.isApproved).length} left'),
  //                               backgroundColor: Colors.orange.shade200,
  //                             ),
  //                         ],
  //                       ),
  //                     ),

  //                     const SizedBox(height: 10),

  //                     // Task List
  //                     Expanded(
  //                       child: BlocBuilder<TaskBloc, TaskState>(
  //                         builder: (context, state) {
  //                           if (state is TaskLoading) {
  //                             return const Center(child: CircularProgressIndicator());
  //                           }

  //                           if (state is TaskError) {
  //                             return Center(child: Text('Error: ${state.message}'));
  //                           }

  //                           if (state is TaskLoaded) {
  //                             final pendingTasks = state.tasks
  //                                 .where((task) => !task.isApproved)
  //                                 .toList();

  //                             if (pendingTasks.isEmpty) {
  //                               return Center(
  //                                 child: Column(
  //                                   mainAxisAlignment: MainAxisAlignment.center,
  //                                   children: [
  //                                     Icon(
  //                                       Icons.celebration,
  //                                       size: 80,
  //                                       color: Colors.amber.shade600,
  //                                     ),
  //                                     const SizedBox(height: 20),
  //                                     const Text(
  //                                       'All done! 🎉',
  //                                       style: TextStyle(
  //                                         fontSize: 28,
  //                                         fontWeight: FontWeight.bold,
  //                                       ),
  //                                     ),
  //                                     const SizedBox(height: 10),
  //                                     const Text(
  //                                       'Great job!',
  //                                       style: TextStyle(
  //                                         fontSize: 18,
  //                                         color: Colors.black54,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               );
  //                             }

  //                             return ListView.builder(
  //                               padding: const EdgeInsets.symmetric(horizontal: 20),
  //                               itemCount: pendingTasks.length,
  //                               itemBuilder: (context, index) {
  //                                 final task = pendingTasks[index];
  //                                 return _ChildTaskCard(task: task);
  //                               },
  //                             );
  //                           }

  //                           return const SizedBox.shrink();
  //                         },
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
////////////////
@override
Widget build(BuildContext context) {
  return BlocBuilder<ChildBloc, ChildState>(
    builder: (context, childState) {
      return BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          int earnedPoints = 0;
          int totalPoints = 0;
          String childName = '';
          List<Task> pendingTasks = [];

          if (childState is ChildLoaded) {
            earnedPoints = childState.profile.rewardPoints;
            childName = childState.profile.name;
          }

          if (taskState is TaskLoaded) {
            // Calculate total possible points
            for (var task in taskState.tasks) {
              totalPoints += task.priority.points;
            }

            // Get pending tasks
            pendingTasks = taskState.tasks.where((task) => !task.isApproved).toList();

            // Auto-unlock back button if no tasks are left
            if (pendingTasks.isEmpty && !_isBackButtonEnabled) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _isBackButtonEnabled = true;
                  _remainingSeconds = 0;
                });
              });
            }
          }

          // Calculate percentage
          final percentage = totalPoints > 0 
              ? (earnedPoints / totalPoints * 100).round() 
              : 0;

          return WillPopScope(
            onWillPop: () async {
              if (!_isBackButtonEnabled) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '🔒 Back button is locked! Complete tasks to unlock.\n'
                      'Current progress: $percentage% ($earnedPoints/$totalPoints points)',
                      style: const TextStyle(fontSize: 16),
                    ),
                    backgroundColor: Colors.red.shade600,
                    duration: const Duration(seconds: 3),
                  ),
                );
                return false;
              }
              return true;
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text('Hi, $childName! 👋'),
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
                automaticallyImplyLeading: false,
                actions: [
                  if (_isBackButtonEnabled && _remainingSeconds > 0)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock_open, size: 16, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                _formatTime(_remainingSeconds),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    /////////////////////
                    IconButton(
      icon: const Icon(Icons.videogame_asset, size: 32,),
      tooltip: 'Play Game',
      onPressed: () {
        // TODO: navigate to game screen
        Navigator.push(context,
           MaterialPageRoute(builder: (_) => const StarCatchGameScreen()),
         );
      },
    ),
                    ///////////////////
                ],
              ),
              body: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.orange.shade100,
                      Colors.yellow.shade100,
                      Colors.pink.shade50,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Points Display with Percentage
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 32),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Your Points',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '$earnedPoints',
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange,
                                        ),
                                      ),
                                      Text(
                                        ' / $totalPoints',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Progress bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: totalPoints > 0 ? earnedPoints / totalPoints : 0,
                              minHeight: 12,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                percentage >= 75 ? Colors.green :
                                percentage >= 50 ? Colors.blue :
                                percentage >= 25 ? Colors.orange :
                                Colors.red,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$percentage% Complete',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Unlock Back Button Section (only if tasks left)
                    if (!_isBackButtonEnabled && pendingTasks.isNotEmpty && earnedPoints > 0)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _enableBackButtonTemporarily(earnedPoints, totalPoints);
                            final unlockTime = _calculateUnlockTime(earnedPoints, totalPoints);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '🔓 Back button unlocked for ${_formatTime(unlockTime)}!',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                backgroundColor: Colors.green,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: const Icon(Icons.lock_open, size: 18),
                          label: Text(
                            'Unlock Back Button ($percentage%)',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                    // Back Button Status
                    // Container(
                    //   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    //   padding: const EdgeInsets.all(12),
                    //   decoration: BoxDecoration(
                    //     color: _isBackButtonEnabled ? Colors.green.shade100 : Colors.red.shade100,
                    //     borderRadius: BorderRadius.circular(15),
                    //     border: Border.all(
                    //       color: _isBackButtonEnabled ? Colors.green.shade300 : Colors.red.shade300,
                    //       width: 2,
                    //     ),
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       Icon(
                    //         _isBackButtonEnabled ? Icons.lock_open : Icons.lock,
                    //         color: _isBackButtonEnabled ? Colors.green.shade700 : Colors.red.shade700,
                    //       ),
                    //       const SizedBox(width: 10),
                    //       Expanded(
                    //         child: Text(
                    //           _isBackButtonEnabled
                    //               ? (_remainingSeconds > 0
                    //                   ? 'Back button unlocked for ${_formatTime(_remainingSeconds)}'
                    //                   : 'Back button unlocked')
                    //               : 'Back button locked by default. Complete tasks to unlock!',
                    //           style: TextStyle(
                    //             fontSize: 14,
                    //             fontWeight: FontWeight.bold,
                    //             color: _isBackButtonEnabled ? Colors.green.shade700 : Colors.red.shade700,
                    //           ),
                    //         ),
                    //       ),
                          
                    //     ],
                    //   ),
                      
                    // ),
                    // Back Button Status
_isBackButtonEnabled
    ? Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.green.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_open, color: Colors.green.shade700),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _remainingSeconds > 0
                    ? 'Back button unlocked for ${_formatTime(_remainingSeconds)}'
                    : 'Back button unlocked',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ),
          ],
        ),
      )
    : SizedBox.shrink(),






                    const SizedBox(height: 12),

                    // Task List Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          const Text(
                            'Your Tasks',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (taskState is TaskLoaded)
                            Chip(
                              label: Text('${pendingTasks.length} left'),
                              backgroundColor: Colors.orange.shade200,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Task List
                    Expanded(
                      child: BlocBuilder<TaskBloc, TaskState>(
                        builder: (context, state) {
                          if (state is TaskLoading) {
                            return const Center(child: CircularProgressIndicator());
                          }

                          if (state is TaskError) {
                            return Center(child: Text('Error: ${state.message}'));
                          }

                          if (state is TaskLoaded) {
                            if (pendingTasks.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.celebration,
                                      size: 80,
                                      color: Colors.amber.shade600,
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'All done! 🎉',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Great job!',
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: pendingTasks.length,
                              itemBuilder: (context, index) {
                                final task = pendingTasks[index];
                                return _ChildTaskCard(task: task);
                              },
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  ///////////////////
}

class _ChildTaskCard extends StatelessWidget {
  final Task task;

  const _ChildTaskCard({required this.task});

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              Colors.white,
              _getPriorityColor().withOpacity(0.1),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '+${task.priority.points}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              task.description,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),
            if (!task.isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<TaskBloc>().add(MarkTaskCompleted(task.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Task marked as complete! 🎉'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle, size: 24),
                  label: const Text(
                    'Mark as Done',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            if (task.isCompleted && !task.isApproved)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.hourglass_empty, color: Colors.blue.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Waiting for parent approval...',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
