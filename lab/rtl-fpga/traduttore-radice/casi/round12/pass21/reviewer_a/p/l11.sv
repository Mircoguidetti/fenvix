
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam byte S=200; localparam logic [7:0] U=0; localparam [15:0] Q=U+S**2; assign g=Q; assign h=40000;
endmodule
