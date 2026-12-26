module top(input [7:0] a, output [15:0] y, e);
  localparam logic [3:0] B [3] = '{9, 8, 7};
  logic [(B.sum() == 8 ? 3 : 6) - 1 : 0] z;
  assign y = $bits(z); assign e = 3;
endmodule
