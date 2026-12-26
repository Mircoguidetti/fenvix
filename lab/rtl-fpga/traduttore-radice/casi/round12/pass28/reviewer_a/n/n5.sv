//C clk=2,cc=4@1
module n5(input clk, input cc, input [7:0] a, output logic [7:0] o);
 initial begin o = 3; end final $display("%d", cc); always_ff @(posedge clk) if (a[0]) o <= a; else $display("%d", cc);
endmodule
