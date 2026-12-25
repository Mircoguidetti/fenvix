module dv(input clk, input [15:0] n, d, output logic [15:0] q); always_ff @(posedge clk) q <= n / d; endmodule
module j2(input clk, input [15:0] a, output logic [15:0] y); dv u(.clk, .n(a), .d(16'd8), .q(y)); endmodule
