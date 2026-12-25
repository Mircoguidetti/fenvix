module t_i5(input clk, input signed [31:0] a, output logic signed [31:0] o); wire [31:0] c = '1; wire signed [31:0] n = {~c[0], c[31:1]} + 1; assign o = n / $signed(c); endmodule
