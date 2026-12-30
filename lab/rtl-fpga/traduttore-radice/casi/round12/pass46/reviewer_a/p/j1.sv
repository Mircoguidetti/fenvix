module j1(input clk, input [99:0] v, input [6:0] i, output logic [7:0] q, output logic r);
 always_ff @(posedge clk) begin q <= v[i +: 8]; r <= v[i]; end
endmodule
