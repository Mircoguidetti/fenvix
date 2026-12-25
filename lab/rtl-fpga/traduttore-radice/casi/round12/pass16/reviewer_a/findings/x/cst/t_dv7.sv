module t_dv7(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [7:0] x=-128,y=-1; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
