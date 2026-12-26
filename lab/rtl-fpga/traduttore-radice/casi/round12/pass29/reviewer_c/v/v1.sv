module v1(input clk, input c, input [3:0] i, input [1:0] d, output logic [1:0][7:0][1:0] v);
 always_ff @(posedge clk) v[c][i] <= d;
endmodule
