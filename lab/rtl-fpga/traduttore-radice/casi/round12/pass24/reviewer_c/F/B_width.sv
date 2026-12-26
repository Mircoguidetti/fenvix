module top(input [7:0] a, output [15:0] y, e);
  localparam logic [3:0][7:0] A2 = 32'h0102_0304;
  logic [8'(A2 >> 8) - 1 : 0] z;
  assign y = $bits(z); assign e = 3;
endmodule
