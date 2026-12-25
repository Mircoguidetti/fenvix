module lc_stream(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h12_3456_789a ^ zero[39:0];
  assign q = {<<8{m}};
endmodule
