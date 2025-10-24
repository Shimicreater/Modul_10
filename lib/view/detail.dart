import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:game_app/viewmodel/fetchgame.dart';

// ===================== MODELS (AMAN DARI NULL) =====================

class DetailGame {
  final String title;
  final String thumbnail;
  final String description;
  final MinimumSystemRequirements? minimumSystemRequirements;
  final List<Screenshot> screenshots;

  DetailGame({
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.minimumSystemRequirements,
    required this.screenshots,
  });

  factory DetailGame.fromJson(Map<String, dynamic> j) {
    return DetailGame(
      title: (j['title'] ?? '').toString(),
      thumbnail: (j['thumbnail'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      minimumSystemRequirements: j['minimum_system_requirements'] != null
          ? MinimumSystemRequirements.fromJson(
        j['minimum_system_requirements'] as Map<String, dynamic>,
      )
          : null,
      screenshots: (j['screenshots'] as List?)
          ?.map((e) => Screenshot.fromJson(e as Map<String, dynamic>))
          .toList() ??
          <Screenshot>[],
    );
  }
}

class MinimumSystemRequirements {
  final String? os;
  final String? processor;
  final String? memory;
  final String? graphics;
  final String? storage;

  const MinimumSystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  factory MinimumSystemRequirements.fromJson(Map<String, dynamic> j) {
    return MinimumSystemRequirements(
      os: j['os'] as String?,
      processor: j['processor'] as String?,
      memory: j['memory'] as String?,
      graphics: j['graphics'] as String?,
      storage: j['storage'] as String?,
    );
  }
}

class Screenshot {
  final String image;
  const Screenshot({required this.image});

  factory Screenshot.fromJson(Map<String, dynamic> j) =>
      Screenshot(image: (j['image'] ?? '').toString());
}

// ===================== PAGE DETAIL =====================

class Detail extends StatelessWidget {
  final int gameTerpilih;
  const Detail({super.key, required this.gameTerpilih});

  Future<DetailGame> fetchData() async {
    final jsonData = await fetchDataFromAPI(gameTerpilih);
    return DetailGame.fromJson(jsonData as Map<String, dynamic>);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amberAccent.shade400,
      body: FutureBuilder<DetailGame>(
        future: fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak tersedia'));
          }

          final game = snapshot.data!;

          return Column(
            children: [
              // ===== Header: Gambar + Tombol Back =====
              SizedBox(
                width: double.infinity,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(25),
                        bottomRight: Radius.circular(25),
                      ),
                      child: Image.network(
                        game.thumbnail.isEmpty
                            ? 'https://via.placeholder.com/1000x600?text=No+Thumbnail'
                            : game.thumbnail,
                        fit: BoxFit.cover,
                        height: 300,
                        errorBuilder: (_, __, ___) => Container(
                          height: 300,
                          color: Colors.grey.shade300,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image, size: 40),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 25,
                      left: 10,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.black54.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ===== Konten Utama =====
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // System Requirements (tampilkan hanya jika ada)
                        if (game.minimumSystemRequirements != null) ...[
                          _systemRequirements(game.minimumSystemRequirements!),
                          const SizedBox(height: 12),
                        ],

                        // Screenshot (jumlah dinamis)
                        if (game.screenshots.isNotEmpty)
                          SizedBox(
                            height: 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding:
                              const EdgeInsets.symmetric(vertical: 20),
                              itemCount: game.screenshots.length,
                              itemBuilder: (ctx, i) => Padding(
                                padding: EdgeInsets.only(
                                    right: i == game.screenshots.length - 1
                                        ? 0
                                        : 15),
                                child: _itemList(game.screenshots[i].image),
                              ),
                            ),
                          ),

                        // Deskripsi (fallback bila kosong)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 5),
                          child: ReadMoreText(
                            game.description.isEmpty
                                ? 'No description provided.'
                                : game.description,
                            trimLines: 2,
                            colorClickableText: Colors.amberAccent.shade400,
                            trimMode: TrimMode.Line,
                            style: TextStyle(
                              color: Colors.black54.withOpacity(0.8),
                              height: 1.5,
                            ),
                            trimCollapsedText: 'more',
                            trimExpandedText: 'less',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ===================== WIDGET2 BANTUAN =====================

SizedBox _itemList(String url) {
  return SizedBox(
    width: 250,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        url.isEmpty ? 'https://via.placeholder.com/600x400?text=No+Image' : url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade300,
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image),
        ),
      ),
    ),
  );
}

Widget _systemRequirements(MinimumSystemRequirements req) {
  String safe(String? v) => (v == null || v.isEmpty) ? '-' : v;
  return Container(
    padding: const EdgeInsets.all(10),
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Minimum System Requirements',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 5),
        _requirementRow('OS', safe(req.os)),
        _requirementRow('Processor', safe(req.processor)),
        _requirementRow('Memory', safe(req.memory)),
        _requirementRow('Graphics', safe(req.graphics)),
        _requirementRow('Storage', safe(req.storage)),
      ],
    ),
  );
}

Row _requirementRow(String title, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 3,
        child: Text(
          title,
          style: TextStyle(color: Colors.black54.withOpacity(0.8)),
        ),
      ),
      const Expanded(flex: 1, child: Text(':')),
      Expanded(
        flex: 8,
        child: Text(
          value,
          style: TextStyle(color: Colors.black54.withOpacity(0.8)),
        ),
      ),
    ],
  );
}
