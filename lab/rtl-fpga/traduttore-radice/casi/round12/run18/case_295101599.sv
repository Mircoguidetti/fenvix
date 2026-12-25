module case_295101599(input clk, e, f, input [0:0] a, d, output logic [0:0] y, output [0:0] ol0, output [0:0] ol1);
 logic [0:0] l0, l1, k; logic en0, en1, s;
 always @* begin en1 = s; y = d; if ((e & f)) en0 = !e; else y = l1 + 1; case ({e, f}) 0: y = l1 + 1; 1: en0 = 1'b0; default: begin en0 = 1'b0; y = l1 + 1; end endcase case ({e, f}) 0: y = l1; 1: en1 = 1'b1; default: begin en1 = 1'b1; y = l1; end endcase en0 = d[0]; end
 wire w0 = en0 | d[0]; always_latch if (en0) l0 = d;
wire w1 = en1 ^ 1'b1; always_latch if (!en1) l1 = l0;
always_ff @(posedge clk) begin k <= y; s <= e; end
 assign ol0 = l0; assign ol1 = l1;
endmodule
