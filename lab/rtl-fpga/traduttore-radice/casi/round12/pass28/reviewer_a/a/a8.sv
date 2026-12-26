//C clk=2
module a8(input clk, input [3:0] i, input [3:0] d, output logic [7:0] v);
 logic [3:0] k;
 always_ff @(posedge clk) begin k = i; if (k < 8) begin k = k + 2; v[k] <= d[0]; end end
endmodule
