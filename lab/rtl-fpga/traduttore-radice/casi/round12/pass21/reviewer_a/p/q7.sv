
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 reg r=0; always @(posedge clk or negedge c) if (!c) r<=0; else r<=~r; reg z=0; always @(posedge clk or negedge c) z<=c&&!z; assign g=r; assign h=z;
endmodule
