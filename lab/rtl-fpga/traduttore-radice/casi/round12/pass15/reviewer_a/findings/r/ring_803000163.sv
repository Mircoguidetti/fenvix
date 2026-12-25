module t(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always @* begin y = (a + d); en0 = (e ^ f); en1 = !e; if (1'b0) en0 = (e & f); else y = l1; if (a[0]) begin y = l1; en1 = e; end case ({e, f}) 0: y = l0; 1: en0 = f; default: begin en0 = f; y = l0; end endcase end
 wire w0 = en0 | 1'b1; always_latch if (en0 & !e) l0 = a;
wire w1 = en1 | s; always_latch if (!en1) l1 = a;
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
