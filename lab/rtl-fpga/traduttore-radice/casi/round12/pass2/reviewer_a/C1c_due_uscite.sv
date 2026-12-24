module C1c_due_uscite(input clk, input [3:0] a, input [3:0] b, input c, input s, output reg [3:0] q3, output reg [3:0] q4);
  always @* begin q4 = a; if (s) q3 = a; else q4 = b + q3; q3 = b; end
endmodule
