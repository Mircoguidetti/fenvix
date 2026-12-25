module t_sh4(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x='1; wire [39:0] y=40'h100000000; always_ff @(posedge clk) o <= x>>>y; assign p = x>>>y; endmodule
