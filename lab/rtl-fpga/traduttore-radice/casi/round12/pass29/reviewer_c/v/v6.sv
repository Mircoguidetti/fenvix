module v6(input clk, input c, input [3:0] i, input [1:0] d, output logic [1:0][7:0][1:0] v);
 always_ff @(posedge clk) if (c) v[1][i] <= d; else v[0][i] <= d;
endmodule
