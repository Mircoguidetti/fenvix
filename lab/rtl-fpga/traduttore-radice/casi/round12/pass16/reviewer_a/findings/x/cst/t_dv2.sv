module t_dv2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x={1'b1,79'b0}; wire signed [79:0] y=0; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
