module w3(input clk, input [2:0] i, input [7:0] d, input e, output logic [7:0] v);
 always @* begin v[7:4] = d[7:4]; if ({i,1'b0,i} >= 7'd4) v[i] = e; end
 always @* begin v[3:0] = d[3:0]; end
endmodule
