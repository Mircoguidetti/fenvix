// r17
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam logic [7:0] Y = 300.7;
 assign g = Y + a;
 assign h = a + 8'd45;
endmodule
