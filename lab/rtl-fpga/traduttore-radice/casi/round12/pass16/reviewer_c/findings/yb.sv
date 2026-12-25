module yb(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic c2; always_ff @(posedge clk) c2 <= ~c2; logic [7:0] q; always_ff @(posedge clk) q <= d; always_ff @(posedge c2) o <= q;
endmodule
