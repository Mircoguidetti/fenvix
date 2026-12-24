module C1d(input clk, input [3:0] a, input [3:0] b, input c, input s, output reg [3:0] q3, output reg [3:0] q4);
  always @* begin q4 = a + b; if (c) begin if (s) {q3[0], q3[3:1]} = a; else {q4[0], q4[3:1]} = (b + q3); end q3 = b; end
endmodule
