module r2_giusto(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 reg [7:0] st; initial st = 8'h00; always @* st = 8'h41; assign z = st; always @(posedge clk) y <= st + a;
endmodule
