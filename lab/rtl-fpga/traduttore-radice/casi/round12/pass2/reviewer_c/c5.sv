module c5(input clk, input en, input [3:0] a, input [1:0] c, output reg [3:0] y, output [3:0] z);  assign z=a; wire [3:0] l, m; assign l = m + a; assign m = l + 1;  always @* if (en) y = a; endmodule
