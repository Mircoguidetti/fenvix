//C clk=2,cc=4@1
module sub(input logic [1:0] k, input a, output logic q); always_latch if (!k[1]) q = 1; else if (k[0]) q = a; endmodule
module b1(input clk, input cc, input a, output logic [7:0] o);
 logic l; sub s(.k({cc, a}), .a(clk), .q(l));
 always_ff @(posedge l) o <= o + 1;
endmodule
