
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [3:0] p=a[3:0]; assign g=p>1'sb1; assign h={~a[3],a[2:0]}>7;
endmodule
