module t_pw2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-1,y=-3; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
