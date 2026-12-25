module t_dva(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [39:0] x=40'h8000000000,y=-1; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
