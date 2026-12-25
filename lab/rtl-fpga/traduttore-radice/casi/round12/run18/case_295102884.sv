module case_295102884(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1, output [0:0] ol2);
 logic [0:0] l0, l1, l2, k; logic en0, en1, en2, s;
 always @* begin y = d; en0 = e; en1 = f; en2 = !e; if (a[0]) begin y = l1 + 1; en1 = 1'b1; end case ({e, f}) 0: y = l0; 1: en0 = a[0]; default: begin en0 = a[0]; y = l0; end endcase end
 wire w0 = en0 ^ 1'b0; always_latch if (en0) l0 = (a + d);
wire w1 = en1 ^ d[0]; always_latch if (w1) l1 = a;
wire w2 = en2 & !e; always_latch if (en2) l2 = (a ^ d);
always_ff @(posedge clk) begin k <= y; s <= (e ^ f); end
 assign ol0 = l0; assign ol1 = l1; assign ol2 = l2;
endmodule
