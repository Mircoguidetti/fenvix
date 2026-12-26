
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=15; wire signed [7:0] x=a; assign g=x inside {S}; assign h=a==255;
endmodule
