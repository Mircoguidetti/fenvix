module v5(input clk, input [1:0] c, input [3:0] i, input [7:0] d, output logic [3:0][3:0][7:0] v);
 always_ff @(posedge clk) v[c][i] <= d;
endmodule
