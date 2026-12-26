
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 logic ck; assign ck=clk&c; reg [7:0] x=0; always @(posedge ck) x<=a; assign g=x; assign h=x;
endmodule
