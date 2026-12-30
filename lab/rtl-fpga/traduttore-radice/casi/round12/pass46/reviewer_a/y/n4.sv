module n4(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 always_ff @(posedge clk iff en or negedge rst_n) if (!rst_n) q <= 0; else q <= q + a; always_ff @(negedge clk iff !en) o <= q;
endmodule
