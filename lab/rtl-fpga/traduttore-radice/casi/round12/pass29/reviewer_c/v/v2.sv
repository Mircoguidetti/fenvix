module v2(input clk, input c, input [3:0] i, input [3:0] d, output logic [1:0][3:0][3:0] v);
 always_ff @(posedge clk) v[c][i] <= d;
endmodule
