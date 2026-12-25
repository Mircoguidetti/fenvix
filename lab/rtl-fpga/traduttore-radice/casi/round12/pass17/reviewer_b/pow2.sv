module pow2(input clk, input signed [7:0] x, output [31:0] p, output [31:0] m, output [31:0] k);
  wire [31:0] zero = 0;
  assign p = zero + x**2;      // standard: x becomes unsigned: 255*255 for x = 8'hff
  assign m = zero + x*x;       // the same thing written with *: Verilator follows the standard
  assign k = 32'd0 + x**3;
endmodule
