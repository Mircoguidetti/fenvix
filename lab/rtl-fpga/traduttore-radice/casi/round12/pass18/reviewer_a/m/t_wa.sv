module t_wa(input clk, input [7:0] a, output [7:0] y, z); logic [47:0] v; wire [5:0] n = 44; assign v = {6{a}}; assign y = v[n +: 8]; assign z = v[n + 6'd2 -: 8]; endmodule
