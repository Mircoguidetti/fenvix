module e9(input clk, input [3:0] cen, input [3:0][3:0] d, output logic [3:0][3:0] q); logic [3:0] ck; dck u [3:0] (.c(clk), .e(cen), .g(ck)); for (genvar i = 0; i < 4; i++) always_ff @(posedge ck[i]) q[i] <= d[i] + (i ? q[i ? i-1 : 0] : 0); endmodule
module dck(input c, e, output g); reg l; always_latch if (!c) l = e; assign g = l & c; endmodule
