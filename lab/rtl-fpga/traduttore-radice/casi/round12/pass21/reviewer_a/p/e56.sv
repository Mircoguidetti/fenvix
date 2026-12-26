
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g={"a",a}; assign h={8'h61,a};
endmodule
