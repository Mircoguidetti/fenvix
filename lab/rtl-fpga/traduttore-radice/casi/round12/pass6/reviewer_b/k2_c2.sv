module c2(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 reg [7:0] st; reg one; initial st = 8'hff; initial one = 1; always @(*) if (one) st = 8'h3; assign z = st; always @(posedge clk) y <= st + a;
endmodule
