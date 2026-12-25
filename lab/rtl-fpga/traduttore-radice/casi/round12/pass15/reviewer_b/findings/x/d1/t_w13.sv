module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w13(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; function automatic int nx(input int x); return x + 1; endfunction always_ff @(posedge clk) begin m[nx(p)] <= d; end assign o = m[p]; endmodule
