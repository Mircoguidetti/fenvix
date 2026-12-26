module b2(input clk, input [2:0] n, i, input [3:0] d, output logic [8:1][3:0] q);
 always_ff @(posedge clk) q[i + n] <= d;
endmodule
