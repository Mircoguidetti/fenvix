module b1(input clk, input [2:0] n, input [3:0] d, output logic [8:2][3:0] q);
 always_ff @(posedge clk) q[n] <= d;
endmodule
