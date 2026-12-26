module w9(input clk, input [2:0] i, input [7:0] d, input e, output logic [7:0] v, output logic [7:0] q);
 always @(posedge clk) begin v[3:0] = d[3:0]; end
 always @(posedge clk) begin if ({i,1'b0,i} >= 7'd4) v[i] = e; q <= v; end
endmodule
