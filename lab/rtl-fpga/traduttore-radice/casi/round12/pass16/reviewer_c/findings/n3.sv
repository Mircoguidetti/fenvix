module n3(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; logic [2:0] p; logic [7:0] q; always_ff @(posedge clk) begin p = a[2:0]; m[p + 1] = d; q <= m[p+1]; end
 assign o = q;
endmodule
