module t(input clk, input [3:0] a, output logic [3:0] y); struct packed {logic c; logic r;} s; assign s = {clk, a[0]}; always_ff @(posedge s.c) if (s.r) y <= 0; else y <= y + a; endmodule
