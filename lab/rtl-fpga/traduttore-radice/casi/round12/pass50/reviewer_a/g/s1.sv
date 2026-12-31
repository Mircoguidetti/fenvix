module t(input clk, input [3:0] i, input [1:0] j, input we, input [4:0] d, output logic [15:0][3:0][4:0] q);
 always_ff @(posedge clk) if (we) q[i+j][2] <= d;
endmodule
