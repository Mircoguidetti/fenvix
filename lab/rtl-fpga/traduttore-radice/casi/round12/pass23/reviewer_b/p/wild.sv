module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = {a ==? 8'b1??0_01??, a !=? 8'h?3, a==?{b[3:0],4'b?1?0}}; assign r={a[7]&!a[4]&!a[3]&a[2], a[3:0]!=3, a[7:4]==b[3:0]&&a[2]&&!a[0]};

endmodule
