module t_pw8(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [7:0] x=-3; wire [7:0] y=5; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
