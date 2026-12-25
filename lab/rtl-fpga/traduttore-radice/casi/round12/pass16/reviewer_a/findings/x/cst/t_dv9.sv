module t_dv9(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x=-7, y=2; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
