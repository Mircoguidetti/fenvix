//C clk=4,cc=2@0
module n11(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic l; always_latch if (cc) l = a[0]; always_ff @(posedge l) o <= o + 1;
endmodule
