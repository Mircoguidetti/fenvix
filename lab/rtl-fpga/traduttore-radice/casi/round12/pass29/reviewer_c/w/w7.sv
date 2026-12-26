module w7(input clk, input [15:0] a, input [2:0] i, input [7:0] d, input e, output logic [7:0] v, output logic [7:0] q);
 always @(posedge clk) begin v[3:0] = d[3:0]; end
 always @(posedge clk) if ({i,1'b0,i} >= 7'd4) v[i] = e;
 always @(negedge clk) q <= v;
endmodule
