//C clk=2,cc=4@1
module cg(input c, en, te, output g); logic q; always_latch if (~c) q <= en | te; assign g = c & q; endmodule
module n2(input clk, input [1:0] a, input cc, output logic [7:0] o, p);
 wire g1, g2; cg u1(cc, a[0], 1'b0, g1); cg u2(g1, a[1], 1'b0, g2); always_ff @(posedge g2) o <= o + 1; always_ff @(posedge clk) p <= o;
endmodule
