import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'model.dart';

class DetailPage extends StatefulWidget {
  final String restaurantId;
  const DetailPage({super.key, required this.restaurantId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Box<FavoriteModel> _favBox;
  bool isFavorite = false;
  String currentUserId = "";
  
  late Future<RestaurantDetail> _restaurantDetailFuture;

  late ScrollController _scrollController;
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _favBox = Hive.box<FavoriteModel>('favorites');
    _loadUserAndCheckFav();

    _restaurantDetailFuture = ApiSource.getDetail(widget.restaurantId);

    _scrollController = ScrollController()
      ..addListener(() {
        bool showTitle = _scrollController.hasClients &&
            _scrollController.offset >= (250.0 - kToolbarHeight);

        if (_showTitle != showTitle) {
          setState(() {
            _showTitle = showTitle;
          });
        }
      });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadUserAndCheckFav() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString('currentUser') ?? "";
    String key = "${currentUserId}_${widget.restaurantId}";
    if (mounted) {
      setState(() {
        isFavorite = _favBox.containsKey(key);
      });
    }
  }

  void _toggleFavorite(RestaurantDetail rest) {
    String key = "${currentUserId}_${rest.id}";
    if (isFavorite) {
      _favBox.delete(key);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dihapus dari Favorit"), backgroundColor: Colors.red));
    } else {
      _favBox.put(key, FavoriteModel(
        id: rest.id,
        name: rest.name,
        pictureId: rest.pictureId,
        city: rest.city,
        rating: rest.rating,
        userId: currentUserId,
      ));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ditambahkan ke Favorit"), backgroundColor: Colors.green));
    }
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<RestaurantDetail>(
        future: _restaurantDetailFuture, 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.orange));
          if (snapshot.hasError) return const Center(child: Text("Gagal memuat detail"));
          if (!snapshot.hasData) return const Center(child: Text("Data kosong"));

          final rest = snapshot.data!;
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                expandedHeight: 250.0, 
                floating: false,
                pinned: true,
                backgroundColor: Colors.orange,
                elevation: 0,
                
                title: _showTitle 
                    ? Text(rest.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                    : null,
                
                centerTitle: true,

                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
                
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    ApiSource.imageUrl(rest.pictureId),
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, _) => Container(color: Colors.grey[300], child: const Icon(Icons.image_not_supported)),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red, size: 20),
                        onPressed: () => _toggleFavorite(rest),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rest.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Expanded(child: Text("${rest.address}, ${rest.city}", style: TextStyle(color: Colors.grey[600], fontSize: 14))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            const SizedBox(width: 4),
                            Text("${rest.rating} / 5.0", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider()),
                        
                        const Text("Deskripsi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          rest.description, 
                          textAlign: TextAlign.justify, 
                          style: TextStyle(color: Colors.grey[800], height: 1.5)
                        ),
                        const SizedBox(height: 24),
                        
                        const Text("Kategori", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: rest.categories.map((e) => Chip(
                            label: Text(e, style: const TextStyle(color: Colors.orange)),
                            backgroundColor: Colors.white,
                            shape: const StadiumBorder(side: BorderSide(color: Colors.orange)),
                          )).toList(),
                        ),
                        
                        const SizedBox(height: 24),
                        const Text("Menu Makanan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: rest.foods.map((e) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50, 
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(e, style: TextStyle(color: Colors.orange.shade900)),
                          )).toList(),
                        ),
                        const SizedBox(height: 24),
                        const Text("Menu Minuman", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: rest.drinks.map((e) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50, 
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(e, style: TextStyle(color: Colors.orange.shade900)),
                          )).toList(),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}