module t_dv6(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=32'h80000000,y=-1; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
