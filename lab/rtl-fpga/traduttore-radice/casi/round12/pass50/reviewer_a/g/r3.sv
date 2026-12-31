module t(input clk, input [1:0] i, input [1:0] k, input d, input we, output logic [2:0][2:0][4:0] q);
 always_ff @(posedge clk) if (we) q[i+1][2][k] <= d;
endmodule
