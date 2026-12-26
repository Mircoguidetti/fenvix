
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=-a**2; assign h=(-{24'd0,a})*(-{24'd0,a});
endmodule
