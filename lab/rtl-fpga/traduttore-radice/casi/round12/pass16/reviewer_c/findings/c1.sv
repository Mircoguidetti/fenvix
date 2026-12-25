module c1(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic q; always_latch if (en) q <= a[0];
 always_ff @(posedge q) o <= d;
endmodule
