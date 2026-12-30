module case_1140800818(input clk, e, f, input [32:0] a, d, output logic [32:0] y, output [32:0] ol0, output [32:0] ol1, output [32:0] ol2);
 logic [32:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always @* begin en0 = !e; y = (a + d); en2 = !e; en1 = d[0]; case ({e, f}) 0: y = l2 + 1; 1: en1 = f; default: begin en1 = f; y = l2 + 1; end endcase case ({e, f}) 0: y = l2; 1: en2 = !e; default: begin en2 = !e; y = l2; end endcase end
 wire w0 = en0 ^ e; always_latch if (en0 & 1'b0) l0 = d;
wire w1 = en1 | s; always_latch if (!en1) l1 = (a + d);
wire w2 = en2 & 1'b0; always_latch if (w2) l2 = l1;
always_ff @(posedge clk) begin k <= k + a; s <= 1'b0; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
