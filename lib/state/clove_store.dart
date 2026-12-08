import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../services/api_service.dart';

class CloveStoreScope extends InheritedNotifier<CloveStore> {
  const CloveStoreScope({
    super.key,
    required CloveStore store,
    required super.child,
  }) : super(notifier: store);

  static CloveStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CloveStoreScope>();
    assert(scope != null, 'CloveStoreScope not found in widget tree');
    return scope!.notifier!;
  }
}

class CloveStore extends ChangeNotifier {
  bool apiConnected = false;

  String storeName = 'CLOVE.';
  String tagline = 'Your Style, Your Story';
  String contactPhone = '+62 21 5550 8840';
  String contactEmail = 'hello@clovefashion.id';
  String operationalHours = 'Senin - Minggu · 09:00 - 21:00 WIB';
  String bannerTitle = 'Diskon Spesial Up to 70%';
  String bannerSubtitle = 'Koleksi Akhir Tahun Pilihan — Potongan Modern & Bahan Bernapas';
  String aboutIntro =
      'CLOVE adalah platform fashion online yang hadir untuk memberikan pengalaman berbelanja pakaian yang mudah, nyaman, dan menyenangkan. Kami menyediakan berbagai pilihan fashion pria dan wanita dengan beragam model, ukuran, dan gaya.';
  String vision =
      'Menjadi platform fashion online yang modern, terpercaya, dan memberikan pengalaman berbelanja yang praktis bagi semua orang.';
  List<String> missions = [
    'Menyediakan produk fashion yang beragam dan berkualitas.',
    'Memberikan pengalaman belanja yang mudah dan nyaman.',
    'Menghadirkan pelayanan pelanggan yang baik.',
    'Mengembangkan platform belanja online yang modern dan inovatif.',
  ];

  final List<CloveUser> users = [
    CloveUser(
      id: '1',
      name: 'Maulidina Nuraeni',
      username: 'maulidina',
      email: 'maulidina@gmail.com',
      phone: '0812-8890-4311',
      role: 'customer',
      password: 'password123',
    ),
    CloveUser(
      id: '2',
      name: 'Admin CLOVE',
      username: 'admin',
      email: 'admin@clove.id',
      phone: '0811-2026-0001',
      role: 'admin',
      password: 'admin123',
    ),
    CloveUser(
      id: '3',
      name: 'Rafi Pratama',
      username: 'rafipratama',
      email: 'rafi.pratama@gmail.com',
      phone: '0813-4421-9810',
      role: 'customer',
      password: 'password123',
    ),
  ];

  CloveUser? currentUser;

  final List<CloveCategory> categories = const [
    CloveCategory(id: 'cat-w-atasan', name: 'Atasan', group: 'women'),
    CloveCategory(id: 'cat-w-kemeja', name: 'Kemeja', group: 'women'),
    CloveCategory(id: 'cat-w-blouse', name: 'Blouse', group: 'women'),
    CloveCategory(id: 'cat-w-celana', name: 'Celana', group: 'women'),
    CloveCategory(id: 'cat-w-rok', name: 'Rok', group: 'women'),
    CloveCategory(id: 'cat-w-dress', name: 'Dress', group: 'women'),
    CloveCategory(id: 'cat-w-outerwear', name: 'Outerwear', group: 'women'),
    CloveCategory(id: 'cat-m-kaos', name: 'Kaos', group: 'men'),
    CloveCategory(id: 'cat-m-kemeja', name: 'Kemeja', group: 'men'),
    CloveCategory(id: 'cat-m-jaket', name: 'Jaket', group: 'men'),
    CloveCategory(id: 'cat-m-hoodie', name: 'Hoodie', group: 'men'),
    CloveCategory(id: 'cat-m-celana', name: 'Celana', group: 'men'),
    CloveCategory(id: 'cat-m-outerwear', name: 'Outerwear', group: 'men'),
    CloveCategory(id: 'cat-acc-bags', name: 'Accessories', group: 'accessories'),
  ];

  List<CloveProduct> products = [
    CloveProduct(
      id: '1',
      name: 'CLOVE Oversize T-Shirt',
      categoryId: 'cat-m-kaos',
      categoryName: 'Kaos',
      genderGroup: 'men',
      price: 99000,
      originalPrice: 149000,
      discountPercent: 34,
      description: 'Kaos oversize premium katun combed 24s adem dengan jahitan rapi.',
      material: '100% Cotton Combed 24s',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Forest Green', Color(0xFF344E41)),
        ProductColor('Charcoal', Color(0xFF28332D)),
        ProductColor('Ivory', Color(0xFFFAF9F6)),
      ],
      stock: 42,
      rating: 4.8,
      reviewCount: 12000,
      soldCount: 1250,
      isFeatured: true,
    ),
    CloveProduct(
      id: '2',
      name: 'Cargo Pants Utility',
      categoryId: 'cat-m-celana',
      categoryName: 'Celana',
      genderGroup: 'men',
      price: 129000,
      originalPrice: 179000,
      discountPercent: 28,
      description: 'Celana cargo relaxed tapered berbahan cotton twill stretch.',
      material: 'Cotton Twill Stretch',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Sage Olive', Color(0xFF6B7755)),
        ProductColor('Forest Green', Color(0xFF344E41)),
        ProductColor('Warm Khaki', Color(0xFFC7B89B)),
      ],
      stock: 30,
      rating: 4.9,
      reviewCount: 842,
      soldCount: 910,
      isFeatured: true,
    ),
    CloveProduct(
      id: '3',
      name: 'Blouse Elegan Sage',
      categoryId: 'cat-w-blouse',
      categoryName: 'Blouse',
      genderGroup: 'women',
      price: 99000,
      originalPrice: 139000,
      discountPercent: 29,
      description: 'Blouse wanita berpotongan lembut dengan kancing mutiara matte.',
      material: 'Rayon Linen Blend',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Sage Green', Color(0xFFA3B18A)),
        ProductColor('Ivory', Color(0xFFFAF9F6)),
      ],
      stock: 25,
      rating: 4.8,
      reviewCount: 615,
      soldCount: 740,
      isFeatured: true,
    ),
    CloveProduct(
      id: '4',
      name: 'Linen Oversized Shirt',
      categoryId: 'cat-w-kemeja',
      categoryName: 'Kemeja',
      genderGroup: 'women',
      price: 165000,
      originalPrice: 210000,
      discountPercent: 21,
      description: 'Kemeja linen sejuk untuk tampilan kasual maupun formal.',
      material: '55% Linen, 45% Cotton',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Soft Beige', Color(0xFFE9E5D9)),
        ProductColor('Forest Green', Color(0xFF344E41)),
      ],
      stock: 20,
      rating: 4.7,
      reviewCount: 380,
      soldCount: 520,
    ),
    CloveProduct(
      id: '5',
      name: 'Forest Tailored Outerwear',
      categoryId: 'cat-w-outerwear',
      categoryName: 'Outerwear',
      genderGroup: 'women',
      price: 289000,
      originalPrice: 360000,
      discountPercent: 20,
      description: 'Outerwear blazer semi-terstruktur khas Forest Green CLOVE.',
      material: 'Poly-Viscose Suiting',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Forest Green', Color(0xFF344E41)),
        ProductColor('Charcoal', Color(0xFF28332D)),
      ],
      stock: 14,
      rating: 4.9,
      reviewCount: 245,
      soldCount: 390,
      isFeatured: true,
    ),
    CloveProduct(
      id: '6',
      name: 'Botanical Midi Dress',
      categoryId: 'cat-w-dress',
      categoryName: 'Dress',
      genderGroup: 'women',
      price: 249000,
      originalPrice: 320000,
      discountPercent: 22,
      description: 'Dress midi dengan tali pinggang lepas-pasang berbahan poplin organik.',
      material: 'Organic Poplin Cotton',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Sage Green', Color(0xFFA3B18A)),
        ProductColor('Champagne Gold', Color(0xFFD6BD8A)),
      ],
      stock: 16,
      rating: 4.9,
      reviewCount: 312,
      soldCount: 415,
    ),
    CloveProduct(
      id: '7',
      name: 'Heavyweight Forest Hoodie',
      categoryId: 'cat-m-hoodie',
      categoryName: 'Hoodie',
      genderGroup: 'men',
      price: 229000,
      originalPrice: 289000,
      discountPercent: 21,
      description: 'Hoodie fleece katun 360 GSM yang hangat dan kokoh.',
      material: '100% Cotton Fleece 360 GSM',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Forest Green', Color(0xFF344E41)),
        ProductColor('Charcoal', Color(0xFF28332D)),
      ],
      stock: 22,
      rating: 4.9,
      reviewCount: 530,
      soldCount: 680,
      isFeatured: true,
    ),
    CloveProduct(
      id: '8',
      name: 'Minimalist Canvas Tote',
      categoryId: 'cat-acc-bags',
      categoryName: 'Accessories',
      genderGroup: 'accessories',
      price: 139000,
      originalPrice: 179000,
      discountPercent: 22,
      description: 'Tas tote kanvas tebal 16oz dengan kompartemen laptop 14 inci.',
      material: 'Organic Canvas 16oz',
      sizes: ['M', 'L'],
      colors: const [
        ProductColor('Charcoal', Color(0xFF28332D)),
        ProductColor('Soft Beige', Color(0xFFE9E5D9)),
      ],
      stock: 5,
      rating: 4.9,
      reviewCount: 280,
      soldCount: 430,
    ),
  ];

  final List<CartItemModel> cartItems = [
    CartItemModel(id: 'c1', productId: '1', size: 'M', colorName: 'Forest Green', quantity: 1),
    CartItemModel(id: 'c2', productId: '2', size: 'M', colorName: 'Sage Olive', quantity: 1),
  ];

  final List<String> wishlistIds = ['1', '2', '3'];

  final List<AddressModel> addresses = [
    AddressModel(
      id: 'a1',
      label: 'Rumah Utama',
      recipientName: 'Maulidina Nuraeni',
      phone: '0812-8890-4311',
      street: 'Jl. Melati No. 12, Sukabumi',
      city: 'Kota Sukabumi',
      province: 'Jawa Barat',
      postalCode: '43111',
      isDefault: true,
    ),
    AddressModel(
      id: 'a2',
      label: 'Kantor Studio',
      recipientName: 'Maulidina Nuraeni',
      phone: '0812-8890-4311',
      street: 'Jl. Dago Pakar No. 88',
      city: 'Kota Bandung',
      province: 'Jawa Barat',
      postalCode: '40135',
      isDefault: false,
    ),
  ];

  final List<VoucherModel> vouchers = [
    VoucherModel(
      id: 'v1',
      code: 'CLOVE20',
      title: 'Diskon 20% Koleksi Pilihan',
      description: 'Potongan 20% maks Rp 50.000 (min. belanja Rp 150.000)',
      type: 'percent',
      value: 20,
      maxDiscount: 50000,
      minSpend: 150000,
      active: true,
    ),
    VoucherModel(
      id: 'v2',
      code: 'GRATISONGKIR',
      title: 'Gratis Ongkos Kirim',
      description: 'Potongan ongkir Rp 16.000 (min. belanja Rp 100.000)',
      type: 'shipping',
      value: 16000,
      maxDiscount: 16000,
      minSpend: 100000,
      active: true,
    ),
    VoucherModel(
      id: 'v3',
      code: 'WELCOME15',
      title: 'Potongan Member Rp 15.000',
      description: 'Berlaku min. belanja Rp 90.000',
      type: 'fixed',
      value: 15000,
      maxDiscount: 15000,
      minSpend: 90000,
      active: true,
    ),
  ];

  final List<CourierModel> couriers = [
    CourierModel(id: 'cur1', name: 'CLOVE Express', service: 'Reguler 1-2 Hari', eta: '1-2 hari kerja', fee: 16000),
    CourierModel(id: 'cur2', name: 'JNE Reguler', service: 'REG Nasional', eta: '2-3 hari kerja', fee: 18000),
    CourierModel(id: 'cur3', name: 'SiCepat Best', service: 'Besok Sampai', eta: '1 hari kerja', fee: 24000),
  ];

  final List<ChatMessageModel> chatMessages = [
    ChatMessageModel(
      id: 'cm1',
      customerId: '1',
      customerName: 'Maulidina Nuraeni',
      senderRole: 'admin',
      senderName: 'Admin CLOVE',
      message: 'Halo Maulidina! Ada yang bisa kami bantu soal ukuran, bahan, atau status pesanan?',
      createdAtLabel: 'Hari ini · 09:00',
      readByAdmin: true,
      readByCustomer: true,
    ),
  ];

  final List<OrderModel> orders = [
    OrderModel(
      id: 'o1',
      orderNumber: '#CLV20261201',
      userId: '1',
      customerName: 'Maulidina Nuraeni',
      items: const [
        OrderItemModel(
          productId: '1',
          productName: 'CLOVE Oversize T-Shirt',
          size: 'M',
          colorName: 'Forest Green',
          unitPrice: 99000,
          quantity: 1,
        ),
        OrderItemModel(
          productId: '2',
          productName: 'Cargo Pants Utility',
          size: 'M',
          colorName: 'Sage Olive',
          unitPrice: 129000,
          quantity: 1,
        ),
      ],
      subtotal: 228000,
      shippingFee: 16000,
      discountAmount: 0,
      totalAmount: 244000,
      addressText: 'Jl. Melati No. 12, Kota Sukabumi, Jawa Barat 43111',
      paymentMethod: 'Transfer Bank',
      paymentStatus: 'Terverifikasi',
      noteToSeller: 'Mohon dikemas rapi.',
      status: 'Dikirim',
      courierName: 'CLOVE Express · JNE Reguler',
      trackingNumber: 'CLV-ID-88492014',
      createdAtLabel: '2 Des 2026 · 14:30',
    ),
    OrderModel(
      id: 'o2',
      orderNumber: '#CLV20261128',
      userId: '1',
      customerName: 'Maulidina Nuraeni',
      items: const [
        OrderItemModel(
          productId: '4',
          productName: 'Linen Oversized Shirt',
          size: 'M',
          colorName: 'Soft Beige',
          unitPrice: 165000,
          quantity: 1,
        ),
      ],
      subtotal: 165000,
      shippingFee: 14000,
      discountAmount: 0,
      totalAmount: 179000,
      addressText: 'Jl. Melati No. 12, Kota Sukabumi, Jawa Barat 43111',
      paymentMethod: 'E-Wallet (OVO, DANA, GoPay)',
      paymentStatus: 'Terverifikasi',
      noteToSeller: '',
      status: 'Selesai',
      courierName: 'SiCepat Best',
      trackingNumber: 'SCP-00291847',
      createdAtLabel: '28 Nov 2026 · 09:15',
    ),
  ];

  final List<ReviewModel> reviews = [
    const ReviewModel(
      id: 'r1',
      productId: '1',
      userName: 'Maulidina Nuraeni',
      rating: 5,
      comment: 'Bahannya adem banget dan warna Forest Green terlihat elegan.',
      dateLabel: '30 Nov 2026',
    ),
    const ReviewModel(
      id: 'r2',
      productId: '2',
      userName: 'Rafi Pratama',
      rating: 5,
      comment: 'Nyaman dipakai seharian dan banyak saku fungsional.',
      dateLabel: '2 Des 2026',
    ),
  ];

  final List<NotificationModel> notifications = [
    NotificationModel(
      id: 'n1',
      targetRole: 'customer',
      title: 'Pesanan #CLV20261201 Sedang Dikirim',
      message: 'Paket Anda sedang menuju Jl. Melati No. 12, Sukabumi.',
      timeLabel: '3 Des 2026',
    ),
    NotificationModel(
      id: 'n2',
      targetRole: 'admin',
      title: 'Stok Menipis: Minimalist Canvas Tote',
      message: 'Sisa 5 unit di gudang.',
      timeLabel: '5 Des 2026',
    ),
  ];

  Future<void> initialize() async {
    try {
      final remote = await ApiService.fetchProducts();
      if (remote.isNotEmpty) {
        products = remote;
        apiConnected = true;
        notifyListeners();
      }
    } catch (_) {
      apiConnected = false;
    }
  }

  CloveProduct? findProduct(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<String?> login(String identifier, String password) async {
    try {
      final remoteUser = await ApiService.login(identifier, password);
      if (remoteUser != null) {
        currentUser = remoteUser;
        apiConnected = true;
        notifyListeners();
        return null;
      }
    } catch (_) {}

    final idLower = identifier.trim().toLowerCase();
    for (final u in users) {
      if ((u.email.toLowerCase() == idLower || u.username.toLowerCase() == idLower) &&
          u.password == password) {
        currentUser = u;
        notifyListeners();
        return null;
      }
    }
    return 'Email/username atau password salah.';
  }

  String? register({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
  }) {
    final e = email.trim().toLowerCase();
    if (users.any((u) => u.email.toLowerCase() == e)) {
      return 'Email sudah terdaftar.';
    }
    final user = CloveUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      username: username.trim().isEmpty ? e.split('@').first : username.trim(),
      email: e,
      phone: phone.trim(),
      role: 'customer',
      password: password,
    );
    users.add(user);
    currentUser = user;
    notifyListeners();
    return null;
  }

  String? resetPassword(String email, String newPass) {
    final e = email.trim().toLowerCase();
    for (final u in users) {
      if (u.email.toLowerCase() == e) {
        u.password = newPass;
        notifyListeners();
        return null;
      }
    }
    return 'Email tidak ditemukan.';
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  void toggleWishlist(String productId) {
    if (wishlistIds.contains(productId)) {
      wishlistIds.remove(productId);
    } else {
      wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(String productId, String size, String colorName) {
    for (final c in cartItems) {
      if (c.productId == productId && c.size == size && c.colorName == colorName) {
        c.quantity += 1;
        c.selected = true;
        notifyListeners();
        return;
      }
    }
    cartItems.add(
      CartItemModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        productId: productId,
        size: size,
        colorName: colorName,
      ),
    );
    notifyListeners();
  }

  void updateCartQty(String cartId, int qty) {
    if (qty <= 0) {
      cartItems.removeWhere((c) => c.id == cartId);
    } else {
      for (final c in cartItems) {
        if (c.id == cartId) c.quantity = qty;
      }
    }
    notifyListeners();
  }

  void toggleCartSelect(String cartId, bool selected) {
    for (final c in cartItems) {
      if (c.id == cartId) c.selected = selected;
    }
    notifyListeners();
  }

  void clearCart() {
    cartItems.clear();
    notifyListeners();
  }

  void addAddress(AddressModel addr) {
    if (addr.isDefault || addresses.isEmpty) {
      for (final a in addresses) {
        a.isDefault = false;
      }
      addr.isDefault = true;
    }
    addresses.add(addr);
    addresses.sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
    notifyListeners();
  }

  void updateAddress(
    String id, {
    required String label,
    required String recipientName,
    required String phone,
    required String street,
    required String city,
    required String province,
    required String postalCode,
  }) {
    for (final a in addresses) {
      if (a.id == id) {
        a.label = label;
        a.recipientName = recipientName;
        a.phone = phone;
        a.street = street;
        a.city = city;
        a.province = province;
        a.postalCode = postalCode;
      }
    }
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    for (final a in addresses) {
      a.isDefault = a.id == id;
    }
    addresses.sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
    notifyListeners();
  }

  void deleteAddress(String id) {
    final idx = addresses.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    final wasDefault = addresses[idx].isDefault;
    addresses.removeAt(idx);
    if (wasDefault && addresses.isNotEmpty) {
      addresses.first.isDefault = true;
    }
    notifyListeners();
  }

  String? updateProfile({
    String? name,
    String? phone,
    String? email,
    String? currentPassword,
    String? newPassword,
  }) {
    final u = currentUser;
    if (u == null) return 'Silakan login terlebih dahulu.';
    if (newPassword != null && newPassword.isNotEmpty) {
      if (u.password != (currentPassword ?? '')) {
        return 'Password lama tidak sesuai.';
      }
      if (newPassword.length < 6) {
        return 'Password baru minimal 6 karakter.';
      }
      u.password = newPassword;
    }
    if (name != null && name.trim().isNotEmpty) u.name = name.trim();
    if (phone != null && phone.trim().isNotEmpty) u.phone = phone.trim();
    if (email != null && email.trim().isNotEmpty) u.email = email.trim();
    notifyListeners();
    return null;
  }

  void reorder(OrderModel order) {
    for (final item in order.items) {
      addToCart(item.productId, item.size, item.colorName);
    }
    notifyListeners();
  }

  OrderModel placeOrder({
    required AddressModel address,
    required String paymentMethod,
    required String noteToSeller,
    CourierModel? courier,
    VoucherModel? voucher,
  }) {
    final selected = cartItems.where((c) => c.selected).toList();
    int subtotal = 0;
    final List<OrderItemModel> orderItems = [];
    for (final ci in selected) {
      final prod = findProduct(ci.productId);
      if (prod == null) continue;
      subtotal += prod.price * ci.quantity;
      prod.stock = (prod.stock - ci.quantity).clamp(0, 9999);
      prod.soldCount += ci.quantity;
      orderItems.add(
        OrderItemModel(
          productId: prod.id,
          productName: prod.name,
          size: ci.size,
          colorName: ci.colorName,
          unitPrice: prod.price,
          quantity: ci.quantity,
        ),
      );
    }

    int shipping = courier?.fee ?? (couriers.isNotEmpty ? couriers.first.fee : 16000);
    int discount = 0;
    if (voucher != null && voucher.active && subtotal >= voucher.minSpend) {
      if (voucher.type == 'percent') {
        discount = ((subtotal * voucher.value) ~/ 100).clamp(0, voucher.maxDiscount);
      } else if (voucher.type == 'fixed') {
        discount = voucher.value;
      } else if (voucher.type == 'shipping') {
        shipping = (shipping - voucher.value).clamp(0, 999999);
      }
    }

    final total = (subtotal + shipping - discount).clamp(0, 999999999);
    final orderNum = '#CLV${DateTime.now().year}${DateTime.now().millisecond + 100}';
    final status = paymentMethod.startsWith('COD') ? 'Diproses' : 'Menunggu pembayaran';

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      orderNumber: orderNum,
      userId: currentUser?.id ?? '1',
      customerName: currentUser?.name ?? 'Pelanggan CLOVE',
      items: orderItems,
      subtotal: subtotal,
      shippingFee: shipping,
      discountAmount: discount,
      totalAmount: total,
      addressText: '${address.street}, ${address.city}, ${address.province} ${address.postalCode}',
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod.startsWith('COD') ? 'COD' : 'Menunggu',
      noteToSeller: noteToSeller,
      status: status,
      courierName: courier != null ? '${courier.name} · ${courier.service}' : 'CLOVE Express · Reguler',
      trackingNumber: 'CLV-ID-${DateTime.now().millisecondsSinceEpoch % 10000000}',
      createdAtLabel: 'Baru saja',
    );

    orders.insert(0, order);
    cartItems.removeWhere((c) => c.selected);
    notifications.insert(
      0,
      NotificationModel(
        id: 'na-${DateTime.now().millisecondsSinceEpoch}',
        targetRole: 'admin',
        title: 'Pesanan Baru $orderNum',
        message: '${order.customerName} memesan senilai ${formatRupiah(total)}',
        timeLabel: 'Baru saja',
      ),
    );
    notifyListeners();
    return order;
  }

  void updateOrderStatus(String orderId, String newStatus) {
    for (final o in orders) {
      if (o.id == orderId) {
        if (newStatus == 'Dibatalkan' && o.status != 'Dibatalkan') {
          for (final item in o.items) {
            final prod = findProduct(item.productId);
            if (prod != null) prod.stock += item.quantity;
          }
        }
        o.status = newStatus;
        if (newStatus == 'Diproses') o.paymentStatus = 'Terverifikasi';
      }
    }
    notifyListeners();
  }

  void addReview(String productId, int rating, String comment) {
    reviews.insert(
      0,
      ReviewModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: productId,
        userName: currentUser?.name ?? 'Pelanggan',
        rating: rating,
        comment: comment,
        dateLabel: 'Baru saja',
      ),
    );
    final prod = findProduct(productId);
    if (prod != null) prod.reviewCount += 1;
    notifyListeners();
  }

  void saveProduct(CloveProduct product, {bool isEdit = false}) {
    if (isEdit) {
      final idx = products.indexWhere((p) => p.id == product.id);
      if (idx >= 0) products[idx] = product;
    } else {
      products.insert(0, product);
    }
    notifyListeners();
  }

  void deleteProduct(String id) {
    products.removeWhere((p) => p.id == id);
    cartItems.removeWhere((c) => c.productId == id);
    wishlistIds.remove(id);
    notifyListeners();
  }

  void addVoucher({
    required String code,
    required String title,
    required String description,
    required String type,
    required int value,
    required int maxDiscount,
    required int minSpend,
  }) {
    vouchers.insert(
      0,
      VoucherModel(
        id: 'v-${DateTime.now().millisecondsSinceEpoch}',
        code: code.trim().toUpperCase(),
        title: title.trim(),
        description: description.trim(),
        type: type,
        value: value,
        maxDiscount: maxDiscount,
        minSpend: minSpend,
        active: true,
      ),
    );
    notifyListeners();
  }

  void toggleVoucher(String id, bool active) {
    for (final v in vouchers) {
      if (v.id == id) v.active = active;
    }
    notifyListeners();
  }

  void deleteVoucher(String id) {
    vouchers.removeWhere((v) => v.id == id);
    notifyListeners();
  }

  void updateCourier(String id, {required String service, required String eta, required int fee}) {
    for (final c in couriers) {
      if (c.id == id) {
        c.service = service;
        c.eta = eta;
        c.fee = fee;
      }
    }
    notifyListeners();
  }

  void sendChatMessage({
    required String customerId,
    required String customerName,
    required String senderRole,
    required String senderName,
    required String message,
    String? productName,
  }) {
    chatMessages.add(
      ChatMessageModel(
        id: 'cm-${DateTime.now().microsecondsSinceEpoch}',
        customerId: customerId,
        customerName: customerName,
        senderRole: senderRole,
        senderName: senderName,
        message: message.trim(),
        productName: productName,
        createdAtLabel: 'Baru saja',
        readByAdmin: senderRole == 'admin',
        readByCustomer: senderRole == 'customer',
      ),
    );
    notifyListeners();
  }

  void markChatRead(String customerId, String readerRole) {
    for (final m in chatMessages) {
      if (m.customerId == customerId) {
        if (readerRole == 'admin') m.readByAdmin = true;
        if (readerRole == 'customer') m.readByCustomer = true;
      }
    }
    notifyListeners();
  }

  void updateStoreSettings({
  required String storeName,
  required String tagline,
  required String bannerTitle,
  required String bannerSubtitle,
  required String contactPhone,
  required String operationalHours,
}) {
  this.storeName = storeName;
  this.tagline = tagline;
  this.bannerTitle = bannerTitle;
  this.bannerSubtitle = bannerSubtitle;
  this.contactPhone = contactPhone;
  this.operationalHours = operationalHours;
  notifyListeners();
}

String formatRupiah(num amount) {
  final value = amount.toInt().toString();
  final result = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp$result';
}
}
