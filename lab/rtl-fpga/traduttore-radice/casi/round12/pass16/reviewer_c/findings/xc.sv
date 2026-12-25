module xc(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q; always @(posedge clk) begin q = d; q <= a[7:0]; end assign o = q;
endmodule
