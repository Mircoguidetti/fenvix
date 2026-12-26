//C clk=2,cc=2@0
module n10(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic l; always_latch if (cc) l = a[0]; wire g = cc & ~l; always_ff @(posedge g) o <= o + 1;
endmodule
