module t(input clk, input [7:0] a, output logic [7:0] y);
 struct packed {logic [3:0] h, l;} s; assign s = '{h: a[3:0], default: a[7:4]}; assign y = s;
endmodule
