module t_sh2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-5; wire [39:0] y=40'h100000001; always_ff @(posedge clk) o <= x>>y; assign p = x>>y; endmodule
