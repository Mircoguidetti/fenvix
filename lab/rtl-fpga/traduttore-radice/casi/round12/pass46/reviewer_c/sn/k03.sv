module k03(input clk, input [63:0] d, input [5:0] n, output logic [63:0] q, output logic [6:0] c); // while loop with a counter
always_comb begin int i; i = 0; c = 0; while (i < 64) begin if (i >= n && d[i]) c++; i++; end end always_ff @(posedge clk) begin int j; j = 63; do begin q[j] <= d[63-j]; j--; end while (j >= 0); end endmodule
