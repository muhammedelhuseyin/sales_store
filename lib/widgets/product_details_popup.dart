import 'package:flutter/material.dart';
import 'package:sales_store/screens/payment_method_screen.dart';
import 'package:sales_store/widgets/container_button_modal.dart';

class ProductDetailsPopUp extends StatefulWidget {
  final List<Color> clrs;
  final List<String> sizes;
  final String price;

  const ProductDetailsPopUp({
    Key? key,
    required this.clrs,
    required this.sizes,
    required this.price,
  }) : super(key: key);

  @override
  _ProductDetailsPopUpState createState() => _ProductDetailsPopUpState();
}

class _ProductDetailsPopUpState extends State<ProductDetailsPopUp> {
  int quantity = 1;
  String? selectedSize;
  Color? selectedColor;

  final TextStyle iStyle = TextStyle(
    color: Colors.black87,
    fontWeight: FontWeight.w600,
    fontSize: 18,
  );

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          backgroundColor: Colors.transparent,
          context: context,
          builder: (context) {
            return StatefulBuilder(
              builder: (context, setStateModal) {
                return Container(
                  height: screenHeight * 0.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Size: ", style: iStyle),
                                SizedBox(height: screenHeight * 0.03),
                                Text("Color: ", style: iStyle),
                                SizedBox(height: screenHeight * 0.03),
                                Text("Quantity: ", style: iStyle),
                              ],
                            ),
                            SizedBox(width: screenWidth * 0.07),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Size Selector
                                Row(
                                  children: widget.sizes.map((size) {
                                    return GestureDetector(
                                      onTap: () {
                                        setStateModal(() {
                                          selectedSize = size;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                                        child: Text(
                                          size,
                                          style: TextStyle(
                                            color: selectedSize == size
                                                ? Colors.red
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                SizedBox(height: screenHeight * 0.026),
                                // Color Selector
                                Row(
                                  children: widget.clrs.map((color) {
                                    return GestureDetector(
                                      onTap: () {
                                        setStateModal(() {
                                          selectedColor = color;
                                        });
                                      },
                                      child: Container(
                                        margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
                                        height: screenHeight * 0.03,
                                        width: screenHeight * 0.03,
                                        decoration: BoxDecoration(
                                          color: color,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: selectedColor == color
                                                ? Colors.black
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                SizedBox(height: screenHeight * 0.014),
                                // Quantity Selector
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        if (quantity > 1) {
                                          setStateModal(() {
                                            quantity--;
                                          });
                                        }
                                      },
                                      icon: Icon(Icons.remove, color: Colors.red),
                                    ),
                                    Text(quantity.toString(), style: iStyle),
                                    IconButton(
                                      onPressed: () {
                                        if (quantity < 9) {
                                          setStateModal(() {
                                            quantity++;
                                          });
                                        }
                                      },
                                      icon: Icon(Icons.add, color: Colors.green),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        Divider(),
                        SizedBox(height: screenHeight * 0.1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total Payment", style: iStyle),
                            Text(
                              "TL ${int.parse(widget.price.replaceAll(RegExp(r'[^0-9]'), '')) * quantity}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDB3022),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                       InkWell(
  onTap: (selectedSize == null || selectedColor == null)
      ? null
      : () {
          int totalPrice = int.parse(widget.price.replaceAll(RegExp(r'[^0-9]'), '')) * quantity;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentMethodScreen(
                totalPrice: totalPrice,
              ),
            ),
          );
        },
  child: Container(
    width: screenWidth,
    padding: EdgeInsets.symmetric(vertical: 15),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: (selectedSize == null || selectedColor == null)
          ? Colors.grey
          : Color(0xFFDB3022),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      "Checkout",
      style: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
      child: ContainerButtonModal(
        containerWidth: MediaQuery.of(context).size.width / 1.5,
        itext: "Buy Now",
        bgColor: Color(0xFFDB3022),
      ),
    );
  }
}
