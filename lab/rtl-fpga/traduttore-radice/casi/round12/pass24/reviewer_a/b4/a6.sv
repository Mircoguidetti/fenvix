module a6(input clk, input [7:0] a, output logic [7:0] q, r, s);
task automatic step(input logic [7:0] x, inout logic [7:0] y, output logic [7:0] z); logic [7:0] t; t = x ^ y; y = t + 1; z = t; endtask
logic [7:0] st, o; always_ff @(posedge clk) begin automatic logic [7:0] n = st; step(a, n, o); step(n, n, o); st <= n; q <= o; end assign r = st;
always_ff @(posedge clk) begin : named static int c = 0; c = c + 1; s <= c[7:0]; end
endmodule
