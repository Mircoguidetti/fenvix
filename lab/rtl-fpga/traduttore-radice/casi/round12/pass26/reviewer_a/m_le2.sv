let f(x) = x + 1;
module le2(input clk, input [7:0] a, output logic [7:0] q, r); let g(x) = f(x) * 2; if (1) begin : b let g(x) = x - 1; always_ff @(posedge clk) q <= g(a); end always_ff @(posedge clk) begin r <= g(a); end endmodule
