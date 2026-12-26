
module tf8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:-4] v; assign v=a; assign y=v>>>2; assign e=64'($unsigned({{58{a[7]}},a[7:2]})); endmodule 
