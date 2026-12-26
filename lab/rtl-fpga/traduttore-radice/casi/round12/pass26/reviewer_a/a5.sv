package util; let K0 = 8'd3; endpackage
module w4 #(parameter logic [15:0] P = 1)(output [15:0] y); assign y = P; endmodule
module a5(input clk, output [15:0] y, output [2:0] t);
  localparam logic [7:0] K = 200;
  w4 #(.P(K + 8'd100)) u(y);   // 300 for the standard: 16 bits, 6.20.2 and 11.6
  assign t = util::K0;
endmodule
