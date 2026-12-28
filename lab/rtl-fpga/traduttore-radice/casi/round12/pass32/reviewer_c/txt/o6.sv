module t(input [2:0] i, j, input [7:0] a, output o); struct packed {logic c; logic [5:0] v; logic d;} s; assign s = a; assign o = (i < 6 && s.v[i]) || (j < 6 && s.v[j]); endmodule
