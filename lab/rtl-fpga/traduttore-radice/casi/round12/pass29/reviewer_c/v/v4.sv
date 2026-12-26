module v4(input clk, input c, input [3:0] i, input [7:0] d, output logic [1:0][3:0][7:0] v);
 always_ff @(posedge clk) v[c][i] <= d;
endmodule
