import 'package:flutter/material.dart';

// قائمة التبويبات
final List<String> tabs = ["All", "Kids", "Women's", "Shoes", "man"];

class Product {
  final String image;
  final String title;
  final String price;
  final String review;
  final String id;
   final List<String> images;
   final String category;
   final String description;
   final List<Color> clrs;
   String status;  // حالة المنتج
   final List<String> sizes;
    int quantity; // إضافة خاصية quantity

  Product({
    required this.image,
    required this.title,
    required this.price,
    required this.review,
    required this.id,
    required this.images,
    required this.category,
    required this.description,
    required this.clrs,
    required this.sizes, required ,
   this.status = "hazırlanıyor",  // القيمة الافتراضية
    this.quantity = 1, // ��ضافة التحديد للكمية ��لى المنتج
  });

  // تحويل الكائن إلى Map
  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'title': title,
      'price': price,
      'review': review,
      'id': id,
      
      
    };
  }
}

// قائمة المنتجات
final List<Product> products = [
  Product(
    image: "images/image1.jpg",
    title: "Lilac Fluffy Sweater",
    price: "999 TL",
    review: "54",
    id: "1",
    images: ["images/image1.jpg", "images/image1.jpg", "images/image1.jpg"],
    category: "Women's",
    description: "Woolen zipper is very warm and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    
      
    ],
    sizes: ["S", "M", ],
  ),



  Product(
    image: "images/image2.jpg",
    title: "Sweater with Turtleneck",
    price: "1999 TL",
    review: "45",
    id: "2",
    images: ["images/image2.jpg", "images/image2.jpg", "images/image2.jpg"],
    category: "Women's",
    description: "Knitted wool zipper is very comfortable and stylish.",
    clrs: [  
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.amber,
    ],
    sizes: ["S", "M", "L", "XL", ],
  ),
  Product(
    image: "images/image3.jpg",
    title: "Knit Sweater",
    price: "1299 TL",
    review: "67",
    id: "3",
    images: ["images/image3.jpg", "images/image3.jpg", "images/image3.jpg"],
    category: "Kids",
    description: "Zipper win is very stylish and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.amber,
    ],
    sizes: ["S", "M", "L", "XL", "XXL"],
  
  ),
  Product(
    image: "images/image4.jpg",
    title: "Sleeve Hoodie",
    price: "799 TL",
    review: "78",
    id: "4",
    images: ["images/image4.jpg", "images/image4.jpg", "images/image4.jpg"],
    category: "Women's",
    description: "Child win is very stylish and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.amber,
    ],
    sizes: ["S", "M", "L", "XL", "XXL"],
  ),

   Product(
    image: "images/Shoess.jpg",
    title: "Shoes",
    price: "949 TL",
    review: "254",
    id: "9",
    images: ["images/Shoess.jpg", "images/Shoess.jpg", "images/Shoess.jpg"],
    category: "Shoes",
    description: "Woolen zipper is very warm and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    
      
    ],
    sizes: ["40", "41", "42" ,  ],
  ),




  Product(
    image: "images/man.jpg",
    title: "Men Hoodie",
    price: "1586 TL",
    review: "214",
    id: "10",
    images: ["images/man.jpg", "images/man.jpg", "images/man.jpg"],
    category: "man",
    description: "Woolen zipper is very warm and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    
      
    ],
    sizes: ["S", "M","L" ],
  ),


];



// قائمة المنتجات 2222222 2222
final List<Product> otherProducts = [
  Product(
    image: "images/image11.jpg",
    title: "Chunky Knit Sweater",
    price: "999 TL",
    review: "54",
    id: "5",
    images: ["images/image11.jpg", "images/image11.jpg", "images/image11.jpg"],
    category: "Women's",
    description: "Woolen zipper is very warm and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    ],
    sizes: ["S", "M", ],
  ),


  
  Product(
    image: "images/bes.png",
    title: "Jacket",
    price: "1999 TL",
    review: "45",
    id: "6",
    images: ["images/bes.png","images/bes.png","images/bes.png",],
    category: "Wool",
    description: "Knitted wool zipper is very comfortable and stylish.",
    clrs: [  
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.amber,
    ],
    sizes: ["S", "M", "L", "XL", ],
  ),
  Product(
    image: "images/hod.png",
    title: "hodi",
    price: "1299 TL",
    review: "67",
    id: "7",
    images: [ "images/hod.png", "images/hod.png", "images/hod.png",],
    category: "hoodi",
    description: "Zipper win is very stylish and comfortable.",
    clrs: [  
    Colors.red,
    Colors.blue,
    Colors.amber,
    ],
    sizes: ["S", "M", "L", "XL", ],
  
  ),
  Product(
    image: "images/bot.png",
    title: "Shoes",
    price: "899 TL",
    review: "78",
    id: "8",
    images: [ "images/bot.png",  "images/bot.png",  "images/bot.png",],
    category: "bot",
    description: "Child win is very stylish and comfortable.",
    clrs: [  
    Colors.blue,
    Colors.green,
    Colors.amber,
    ],
    sizes: ["40", "41", "42", "43", ],
  ),
];



// قائمة صور السلايدر
final List<String> imageList = [
  "images/image9.jpg",
  "images/image8.jpg",
  "images/image7.jpg",
  "images/imagee.jpg",
];


// قائمة صور السلايدر
