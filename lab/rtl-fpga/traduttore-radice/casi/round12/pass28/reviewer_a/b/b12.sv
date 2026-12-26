//C clk=2,cc=4@1,dd=6
module b12(input clk, input cc, input dd, input [7:0] a, output logic [7:0] o, output logic q);
 logic l, l2; always_latch if (!cc) l = a[0]; always_latch if (cc) l2 = l ^ dd;
 always_ff @(posedge clk) q <= l2;
 always_comb begin o = 0; if (l2) o = a; end
endmodule
