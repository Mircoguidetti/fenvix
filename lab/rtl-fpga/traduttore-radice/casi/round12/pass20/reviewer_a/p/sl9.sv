
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output [7:0] r); if (x) r = v; endtask logic [7:0] h; always @* tk(c, a, h); assign o = h; logic [7:0] z; always_latch if (c) z = a; assign e = z;
endmodule
