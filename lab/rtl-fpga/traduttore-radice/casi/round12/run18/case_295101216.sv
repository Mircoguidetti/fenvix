module case_295101216(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always @* begin y = (a ^ d); en0 = 1'b1; en1 = !e; case ({e, f}) 0: y = l0; 1: en1 = (e ^ f); default: begin en1 = (e ^ f); y = l0; end endcase if (d[0]) begin y = l1 + 1; en1 = 1'b0; end end
 wire w0 = en0 ^ !e; always_latch if (en0 & s) l0 = (a + d);
wire w1 = en1 | 1'b1; always_latch if (en1) l1 = l0;
always_ff @(posedge clk) begin k <= y; s <= 1'b0; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
