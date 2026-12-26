module c2(input [2:0] i, input [7:0] d, input e, output logic [7:0] v);
 always @* v[0] = d[0];
 always @* begin v[7:1] = d[7:1]; if ({i, 1'b0, i} >= 7'd4) v[i] = e; end
endmodule
