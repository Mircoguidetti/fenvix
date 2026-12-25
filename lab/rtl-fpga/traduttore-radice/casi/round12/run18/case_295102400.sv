module case_295102400(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always @* begin y = a; en0 = (e ^ f); en1 = a[0]; case ({e, f}) 0: y = l0; 1: en0 = s; default: begin en0 = s; y = l0; end endcase y = l0; if (d[0]) en0 = 1'b0; else y = l1 + 1; end
 wire w0 = en0 | a[0]; always_latch if (en0 & d[0]) l0 = d;
wire w1 = en1 & s; always_latch if (en1) l1 = (a + d);
always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
