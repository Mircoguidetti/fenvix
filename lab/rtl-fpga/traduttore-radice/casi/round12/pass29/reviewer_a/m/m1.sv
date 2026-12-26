module m1(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; if (P[9:4]==6'd3) assign o=a; else assign o=~a;
endmodule
