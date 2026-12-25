module t(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always @* begin y = (a ^ d); en0 = 1'b0; en1 = d[0]; case ({e, f}) 0: y = l1 + 1; 1: en0 = (e ^ f); default: begin en0 = (e ^ f); y = l1 + 1; end endcase if (a[0]) en0 = d[0]; else y = l0 + 1; case ({e, f}) 0: y = l1; 1: en0 = 1'b0; default: begin en0 = 1'b0; y = l1; end endcase end
 wire w0 = en0 ^ d[0]; always_latch if (en0) l0 = d;
wire w1 = en1 | e; always_latch if (en1) l1 = l0;
always_ff @(posedge clk) begin k <= k + a; s <= e; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
