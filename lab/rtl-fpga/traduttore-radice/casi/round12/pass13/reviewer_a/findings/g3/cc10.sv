module cc10(input clk, input [7:0] a, output logic [7:0] q);
 struct packed { logic [3:0] h; logic [3:0] l; } s; assign s.h = 4'd2; assign s.l = a[3:0]; always_ff @(posedge clk) q <= s;
endmodule
