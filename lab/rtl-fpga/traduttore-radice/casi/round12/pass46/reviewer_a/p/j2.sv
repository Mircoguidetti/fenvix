module j2(input clk, input [39:0] v, input [5:0] i, output logic [7:0] q, output logic r, output [7:0] o);
 always_ff @(posedge clk) begin q <= v[i +: 8]; r <= v[i]; end assign o = v[i +: 8];
endmodule
