module s(input clk, input [7:0] d); logic [7:0] q; always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [7:0] d, output logic [7:0] o); s u(clk, d); assign o = u.q; endmodule
