PANDA vs FARABE — Unity Android 3D Fighting Starter

গুরুত্বপূর্ণ: এই ZIP-এ Unity C# gameplay scripts আছে। Unity-র .unity scene, 3D model, rig, animation, textures ও UI assets নিজে Unity Editor-এ বসাতে হবে। Script একাই AAA 3D game বানায় না।

Unity setup:
1. Unity Hub থেকে Unity 2022.3 LTS (বা নতুন LTS) দিয়ে 3D project তৈরি করো।
2. Assets/Scripts ফোল্ডারে ZIP-এর C# scripts রাখো।
3. Panda ও Farabe character model scene-এ বসাও। তোমার ছবিগুলো Reference; এগুলো সরাসরি animated 3D model নয়। Accurate look পেতে custom 3D modeling/rigging দরকার।
4. দুই চরিত্রে CharacterController, Animator, FighterHealth, FighterCombat যোগ করো।
5. Panda-তে MobileFighterController যোগ করো।
6. Farabe-তে MobileFighterController + FarabeBossAI যোগ করো।
7. Panda FighterCombat-এর opponentHealth = Farabe Health; Farabe-র opponentHealth = Panda Health সেট করো।
8. Panda controller-এর opponent = Farabe Transform; Farabe controller-এর opponent = Panda Transform।
9. FarabeBossAI-এর panda field-এ Panda Transform drag করো।
10. দুই চরিত্রে AudioSource বসিয়ে clips assign করো। Panda-র pandaVoiceClip-এ তোমার ভিডিও থেকে নেওয়া voice sound দাও। Animation Event থেকে OnHitVoice call করলে নির্দিষ্ট hit frame-এ sound বাজবে।
11. Animator Parameters: Trigger Punch, Kick, Special, Defeat; Bool Block; Float Move। Animator Controller-এ matching animations link করো।
12. Canvas বানিয়ে দুইটি Slider (health), TMP_Text (round/result) ও touch buttons বানাও। Button-এ TouchFightButton attach করে Action নির্বাচন ও references assign করো।
13. EventSystem scene-এ থাকতে হবে; UI Button Image-এ Raycast Target চালু রাখো।
14. CameraFightFollow script Main Camera-তে attach করে Panda/Farabe references দাও।
15. Android Build Support, SDK/NDK ও OpenJDK Unity Hub-এ install করো। Build Settings > Android, Player Settings > Landscape, ARM64 সেট করো।
16. ফোনে test করো; low-end ফোনের জন্য shadow quality, texture size ও effects কমাও।

Mobile controls: Punch, Kick, Special, Block ও directional touch buttons।
AI: Farabe approach করে, distance-এ attack করে, low health-এ মাঝে মাঝে block করে।
Audio: Panda voice clip animation event-এ sync করা যাবে; exact frame sync করতে animation event যোগ করতে হবে।
