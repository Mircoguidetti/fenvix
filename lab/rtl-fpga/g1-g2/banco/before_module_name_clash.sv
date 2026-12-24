// a bench file compiled before the chip, with its own module "inc8" (a library cell with the same name)
module inc8(input [7:0] a, output [7:0] y);
  assign y = a + 8'd16;
endmodule
