module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_ff @(posedge clk iff en) q <= d; always_ff @(posedge clk iff we or negedge rst_n) if (!rst_n) r <= 0; else r <= e;
endmodule
