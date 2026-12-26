module c3(input clk, input [2:0] i, input [1:0] j, input [7:0] d, input e, output logic [7:0] v);
 always @(posedge clk) v[0] <= d[0];
 always @(posedge clk) if ({i, j, i} >= 8'd4) v[i] <= e;
endmodule
