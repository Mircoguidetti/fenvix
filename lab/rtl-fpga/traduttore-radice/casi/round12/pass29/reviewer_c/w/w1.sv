module w1(input clk, input [2:0] i, input [7:0] d, input e, output logic [7:0] v);
 always @(posedge clk) v[3:0] <= d[3:0];
 always @(posedge clk) if ({i,1'b0,i} >= 7'd4) v[i] <= e;
endmodule
