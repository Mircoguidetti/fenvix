module a4s(input clk, input [3:0] d, output logic [3:0] o); parameter K=0; initial o = 3; always @(posedge clk) if (K) o <= d; endmodule
module a4(input clk, input [3:0] a, output [7:0] w); wire [7:0] v; a4s #(0) u0(clk, a, v[3:0]); a4s #(1) u1(clk, a, v[7:4]); assign w = v; endmodule
