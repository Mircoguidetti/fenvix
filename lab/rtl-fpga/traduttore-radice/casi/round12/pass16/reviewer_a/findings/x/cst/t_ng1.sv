module t_ng1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=0; always_ff @(posedge clk) o <= -x; assign p = -x; endmodule
