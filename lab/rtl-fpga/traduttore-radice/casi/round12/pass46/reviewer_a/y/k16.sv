module k16(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic l; always_latch if (clk) l = a[0]; always_ff @(posedge clk) q <= {15'b0, l}; always_ff @(negedge clk) o <= {l, 15'b0};
endmodule
