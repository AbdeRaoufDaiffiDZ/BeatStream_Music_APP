import 'dart:io';

import 'package:client/core/theme/app_pallete.dart';
import 'package:client/core/utils.dart';
import 'package:client/core/widgets/custom_field.dart';
import 'package:client/core/widgets/loader.dart';
import 'package:client/features/home/view/widgets/audio_wave.dart';
import 'package:client/features/home/viewmodel/home_viewmodel.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dotted_border/dotted_border.dart';

class UploadSongPage extends ConsumerStatefulWidget {
  const UploadSongPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _UploadSongPageState createState() => _UploadSongPageState();
}

class _UploadSongPageState extends ConsumerState<UploadSongPage> {
  final TextEditingController _songNameController = TextEditingController();
  final TextEditingController _artistController = TextEditingController();
  Color selectedColor = Pallete.cardColor;
  File? selectedImage;
  File? selectedAudio;
  final formkey = GlobalKey<FormState>();
  void selectAudio() async {
    final pickedAudio = await pickAudio();
    if (pickedAudio != null) {
      setState(() {
        selectedAudio = pickedAudio;
      });
    }
  }

  void selectImage() async {
    final pickedImage = await pickImage();

    if (pickedImage != null) {
      setState(() {
        selectedImage = pickedImage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      homeViewModelProvider.select((val) => val?.isLoading == true),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Song'),
        actions: [
          IconButton(
            onPressed: () {
              if (formkey.currentState!.validate() &&
                  selectedAudio != null &&
                  selectedImage != null) {
                ref
                    .read(homeViewModelProvider.notifier)
                    .uploadSong(
                      song: selectedAudio!,
                      image: selectedImage!,
                      artist: _artistController.text.trim(),
                      songName: _songNameController.text.trim(),
                      color: selectedColor,
                    );
              } else {
                showSnackBar(context, 'messing fields');
              }
            },
            icon: const Icon(Icons.check),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: formkey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: selectImage,
                      child: selectedImage != null
                          ? SizedBox(
                              height: 150,
                              width: double.infinity,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : DottedBorder(
                              radius: const Radius.circular(10),
                              borderType: BorderType.RRect,
                              color: Pallete.borderColor,
                              strokeCap: StrokeCap.round,
                              strokeWidth: 2,
                              dashPattern: const [10, 4],
                              child: const SizedBox(
                                height: 150,
                                width: double.infinity,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.folder_open_rounded, size: 40),
                                    SizedBox(height: 15),
                                    Text(
                                      'Select the thumbnail for your song',
                                      style: TextStyle(fontSize: 15),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),

                    const SizedBox(height: 14),
                    selectedAudio != null
                        ? AudioWave(path: selectedAudio!.path)
                        : CustomField(
                            hintText: 'Pick Song',
                            controller: null,
                            readOnly: true,
                            onTap: selectAudio,
                          ),
                    const SizedBox(height: 20),
                    CustomField(
                      hintText: 'Artist',
                      controller: _artistController,
                      onTap: () {},
                    ),
                    const SizedBox(height: 20),
                    CustomField(
                      hintText: 'Song name',
                      controller: _songNameController,
                      onTap: () {},
                    ),
                    ColorPicker(
                      pickersEnabled: const <ColorPickerType, bool>{
                        ColorPickerType.accent: false,
                        ColorPickerType.primary: true,
                        ColorPickerType.custom: false,
                        ColorPickerType.wheel: false,
                      },
                      onColorChanged: (Color color) {
                        setState(() {
                          selectedColor = color;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isLoading)
            const Opacity(
              opacity: 0.8,
              child: ModalBarrier(dismissible: false, color: Colors.black),
            ),
          if (isLoading)
            const Loader(), // Show loader on top without disposing the form
        ],
      ),
    );
  }

  @override
  void dispose() {
    _songNameController.dispose();
    _artistController.dispose();
    super.dispose();
  }
}
