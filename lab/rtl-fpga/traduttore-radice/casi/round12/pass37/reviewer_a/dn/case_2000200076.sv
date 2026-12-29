module case_2000200076(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always_comb begin y = (a + d); en0 = d[0]; en1 = (e & f); case ({e, f}) 0: y = l1; 1: en1 = e; default: begin en1 = e; y = l1; end endcase end
 wire w0 = en0 ^ a[0]; always_latch if (en0) l0 = (a ^ d);
wire w1 = en1 ^ (e ^ f); always_latch if (en1 & s) l1 = l0;
always_ff @(posedge clk) begin k <= k + a; s <= d[0]; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
