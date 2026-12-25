module t_i3(input clk, input signed [31:0] a, output logic signed [31:0] o); wire [63:0] c = {32'sh80000000, 32'hffffffff}; assign o = $signed(c[63:32]) / $signed(c[31:0]); endmodule
