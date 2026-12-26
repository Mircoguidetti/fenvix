package p; localparam logic [7:0] SIZE [4] = '{8'd100, 8'd80, 8'd60, 8'd40}; endpackage
module t(input [7:0] a, output [15:0] y);
  localparam int TOTAL = p::SIZE.sum();     // the sum of an array of 8 bits has 8 bits: 280 -> 24
  assign y = a + TOTAL;
endmodule
