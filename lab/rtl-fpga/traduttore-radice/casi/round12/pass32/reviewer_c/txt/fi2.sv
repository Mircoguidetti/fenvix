module t(input [7:0] u, input c, input [15:0] s, output logic v); struct packed {logic signed [3:0] i; logic [3:0] j;} f; assign f = u; assign v = s[f.i]; endmodule
