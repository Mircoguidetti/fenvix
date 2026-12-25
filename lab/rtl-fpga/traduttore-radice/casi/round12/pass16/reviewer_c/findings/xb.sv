module xb(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q; always @(posedge clk) q = q + 1; always @(q) o = q + d;
endmodule
