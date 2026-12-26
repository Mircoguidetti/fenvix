
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 reg [7:0] q=0; always @(posedge clk) q<=a; logic [31:0] y=0; always_ff @(posedge clk) y<=$past(q); assign g=y; assign h=y;
endmodule
