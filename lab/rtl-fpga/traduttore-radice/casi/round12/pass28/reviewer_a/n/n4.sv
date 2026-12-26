//C clk=2,cc=4@1
module n4(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic [7:0] c = 0; always_ff @(posedge cc) c <= c + 1; wire tick = c[0]; logic l; always_latch if (tick) l = a[0]; always_ff @(posedge clk iff !l) o <= c;
endmodule
