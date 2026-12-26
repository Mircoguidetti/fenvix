//C clk=2,cc=2@1
module n8(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic l; always_latch if (!cc) l = a[0]; always_ff @(posedge clk) o <= o + l;
endmodule
