module case_295100439(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always_comb begin y = (a + d); en0 = d[0]; en1 = s; en2 = !e; case ({e, f}) 0: y = l2; 1: en0 = f; default: begin en0 = f; y = l2; end endcase if (d[0]) en2 = (e ^ f); else y = l1; y = l1 + 1; end
 wire w0 = en0 & !e; always_latch if (en0) l0 = (a + d);
wire w1 = en1 & 1'b1; always_latch if (en1) l1 = l0;
wire w2 = en2 & e; always_latch if (en2) l2 = l1;
always_ff @(posedge clk) begin k <= l0; s <= 1'b1; end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
