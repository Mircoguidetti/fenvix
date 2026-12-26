
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 task k(input [7:0] x, output logic [7:0] y[2]); y='{x,x+1}; endtask logic [7:0] q[2]; always @(posedge clk) k(a,q); assign g=q[0]; reg [7:0] z=0; always @(posedge clk) z<=a; assign h=z;
endmodule
