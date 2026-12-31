module t(input clk, input [7:0] a, output logic [7:0] y);
 union packed {logic [7:0] b; logic [1:0][3:0] n;} u; assign u.b = a; assign y = {u.n[0], u.n[1]};
endmodule
