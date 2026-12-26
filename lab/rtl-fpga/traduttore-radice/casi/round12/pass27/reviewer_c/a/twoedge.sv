module top(input clk, input rst_n, input clk2, input [3:0] a, output logic [3:0] q, output logic [3:0] r);
 always_ff @(posedge clk or negedge clk2) if (!clk2) q <= a; else q <= q + 1;
 always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) r <= 3; else r <= q;
endmodule
