module n8(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; if (P[9:8]!=2'd1) assign o=a; else assign o=~a;
endmodule
