// chip with a sub-module tree: generate loop, named and unnamed generate blocks, an instance array
module leaf #(parameter W = 8) (input clk, input [W-1:0] a, output reg [W-1:0] y);
  initial y = 0;
  always @(posedge clk) y <= a;
endmodule
module mid(input clk, input [7:0] a, output [7:0] y);
  wire [7:0] t;
  leaf #(.W(8)) u_l(.clk(clk), .a(a), .y(t));
  genvar i;
  for (i = 0; i < 2; i = i + 1) begin : g
    wire [7:0] z;
    leaf #(.W(8)) u_g(.clk(clk), .a(t), .y(z));
  end
  assign y = g[1].z;
endmodule
module h(input clk, input [7:0] d, output [7:0] q);
  wire [3:0] w4;
  mid u_m(.clk(clk), .a(d), .y(q));
  if (1) begin : gx
    leaf #(.W(4)) u_x(.clk(clk), .a(d[3:0]), .y());
  end
  if (1) leaf #(.W(4)) u_un(.clk(clk), .a(d[3:0]), .y());
  leaf #(.W(4)) u_arr[1:0] (.clk(clk), .a(d[3:0]), .y());
endmodule
