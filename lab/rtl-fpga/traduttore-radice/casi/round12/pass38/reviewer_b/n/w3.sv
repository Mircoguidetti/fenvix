module w3(input clk, input [3:0] i, input [7:0] d, input we, input [2:0] wa, output logic [7:0] o, output logic [7:0] v, output logic q);
 logic [7:0] m [0:7];
 always_ff @(posedge clk) begin if (we) m[i] <= d; o <= m[wa]; v[i] <= d[0]; end
endmodule
