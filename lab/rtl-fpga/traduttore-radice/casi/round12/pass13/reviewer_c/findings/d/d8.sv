module d8s(input clk, input [3:0] a, input [3:0] b, output logic [3:0] o); always_ff @(posedge clk) o <= a + b; endmodule
module d8(input clk, input [3:0] a, output [3:0] y);
  d8s u(.clk(clk), .a(a), .o(y));
endmodule
