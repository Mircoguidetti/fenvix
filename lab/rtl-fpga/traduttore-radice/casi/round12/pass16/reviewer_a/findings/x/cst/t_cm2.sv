module t_cm2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [63:0] x=-1; wire [63:0] y=1; always_ff @(posedge clk) o <= x<y; assign p = x<y; endmodule
