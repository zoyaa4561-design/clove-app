import 'package:flutter/material.dart';

class CloveUser {
  String id;
  String name;
  String username;
  String email;
  String phone;
  String role; // 'customer' | 'admin'
  String password;

  CloveUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.role,
    this.password = 'password123',
  });

  factory CloveUser.fromJson(Map<String, dynamic> j) => CloveUser(
        id: j['id'].toString(),
        name: j['name'] ?? '',
        username: j['username'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        role: j['role'] ?? 'customer',
      );
}

class CloveCategory {
  final String id;
  final String name;
  final String group; // 'women' | 'men' | 'accessories'

  const CloveCategory({
    required this.id,
    required this.name,
    required this.group,
  });
}

class ProductColor {
  final String name;
  final Color color;

  const ProductColor(this.name, this.color);
}

class CloveProduct {
  String id;
  String name;
  String categoryId;
  String categoryName;
  String genderGroup;
  int price;
  int originalPrice;
  int discountPercent;
  String description;
  String material;
  List<String> sizes;
  List<ProductColor> colors;
  int stock;
  double rating;
  int reviewCount;
  int soldCount;
  bool isFeatured;
  bool isNew;

  CloveProduct({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.genderGroup,
    required this.price,
    required this.originalPrice,
    required this.discountPercent,
    required this.description,
    required this.material,
    required this.sizes,
    required this.colors,
    required this.stock,
    this.rating = 4.8,
    this.reviewCount = 120,
    this.soldCount = 85,
    this.isFeatured = false,
    this.isNew = true,
  });

  factory CloveProduct.fromJson(Map<String, dynamic> j) {
    final int p = double.tryParse(j['price'].toString())?.round() ?? 99000;
    final int orig = double.tryParse(j['original_price'].toString())?.round() ?? p;
    return CloveProduct(
      id: j['id'].toString(),
      name: j['name'] ?? '',
      categoryId: j['category_id'] ?? '',
      categoryName: j['category_name'] ?? 'Fashion',
      genderGroup: j['gender_group'] ?? 'women',
      price: p,
      originalPrice: orig,
      discountPercent: int.tryParse(j['discount_percent'].toString()) ?? 0,
      description: j['description'] ?? '',
      material: j['material'] ?? 'Organic Cotton',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: const [
        ProductColor('Forest Green', Color(0xFF344E41)),
        ProductColor('Charcoal', Color(0xFF28332D)),
        ProductColor('Ivory', Color(0xFFFAF9F6)),
      ],
      stock: 20,
      rating: double.tryParse(j['rating'].toString()) ?? 4.8,
      reviewCount: int.tryParse(j['review_count'].toString()) ?? 0,
      soldCount: int.tryParse(j['sold_count'].toString()) ?? 0,
      isFeatured: j['is_featured'].toString() == '1',
      isNew: j['is_new'].toString() == '1',
    );
  }
}

class CartItemModel {
  final String id;
  final String productId;
  final String size;
  final String colorName;
  int quantity;
  bool selected;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.size,
    required this.colorName,
    this.quantity = 1,
    this.selected = true,
  });
}

class AddressModel {
  final String id;
  String label;
  String recipientName;
  String phone;
  String street;
  String city;
  String province;
  String postalCode;
  bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.street,
    required this.city,
    required this.province,
    required this.postalCode,
    this.isDefault = false,
  });
}

class VoucherModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String type; // 'percent' | 'fixed' | 'shipping'
  final int value;
  final int maxDiscount;
  final int minSpend;
  bool active;

  VoucherModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    required this.maxDiscount,
    required this.minSpend,
    this.active = true,
  });
}

class CourierModel {
  final String id;
  final String name;
  String service;
  String eta;
  int fee;

  CourierModel({
    required this.id,
    required this.name,
    required this.service,
    required this.eta,
    required this.fee,
  });
}

class ChatMessageModel {
  final String id;
  final String customerId;
  final String customerName;
  final String senderRole; // 'customer' | 'admin'
  final String senderName;
  final String message;
  final String? productName;
  final String createdAtLabel;
  bool readByAdmin;
  bool readByCustomer;

  ChatMessageModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.senderRole,
    required this.senderName,
    required this.message,
    this.productName,
    required this.createdAtLabel,
    this.readByAdmin = false,
    this.readByCustomer = false,
  });
}

class OrderItemModel {
  final String productId;
  final String productName;
  final String size;
  final String colorName;
  final int unitPrice;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.size,
    required this.colorName,
    required this.unitPrice,
    required this.quantity,
  });
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String customerName;
  final List<OrderItemModel> items;
  final int subtotal;
  final int shippingFee;
  final int discountAmount;
  final int totalAmount;
  final String addressText;
  final String paymentMethod;
  String paymentStatus;
  final String noteToSeller;
  String status;
  final String courierName;
  final String trackingNumber;
  final String createdAtLabel;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.customerName,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.discountAmount,
    required this.totalAmount,
    required this.addressText,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.noteToSeller,
    required this.status,
    required this.courierName,
    required this.trackingNumber,
    required this.createdAtLabel,
  });
}

class ReviewModel {
  final String id;
  final String productId;
  final String userName;
  final int rating;
  final String comment;
  final String dateLabel;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });
}

class NotificationModel {
  final String id;
  final String targetRole;
  final String title;
  final String message;
  final String timeLabel;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.targetRole,
    required this.title,
    required this.message,
    required this.timeLabel,
    this.isRead = false,
  });
}
