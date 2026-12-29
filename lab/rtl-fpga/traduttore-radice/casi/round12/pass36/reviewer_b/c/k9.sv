module k9(input clk, input [31:0] k, h, input [7:0] d, output logic [7:0] n, q);
 always_ff @(posedge clk) q <= d;
 wire go = k == (h ^ {h[15:0], h[31:16]}) + 32'h1357;
 always_ff @(posedge go) n <= n + 1;
endmodule
