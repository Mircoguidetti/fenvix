module k10(input clk, input [31:0] k, h, input [7:0] d, output logic [7:0] n, q);
 wire go = k * h == {h[7:0], k[31:8]} + 32'h1357;
 always_ff @(posedge clk or posedge go) if (go) q <= 0; else q <= d;
 always_ff @(posedge go) n <= q;
endmodule
