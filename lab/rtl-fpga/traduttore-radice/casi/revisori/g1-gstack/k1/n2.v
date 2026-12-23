module s(input clk, input rst, input [3:0] x, output [3:0] y); reg [3:0] k; always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= x; assign y = k; endmodule
module s2(input clk, input rn, input [3:0] x, output [3:0] y); reg [3:0] k; always @(posedge clk or negedge rn) if (!rn) k <= 4'd6; else k <= x; assign y = k; endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s u(.clk(clk), .rst(~rst_n), .x(x), .y(o0)); s2 v(.clk(clk), .rn(rst_n), .x(x), .y(o1));
endmodule
