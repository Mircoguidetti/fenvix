module q(input clk, input we, input [3:0] a, output [3:0] o, output p, output r);
  supply1 v; supply0 g; tri1 t; reg [3:0] h;
  always @(posedge clk) if (we & v) h <= a;
  assign o = h; assign p = v; assign r = t | g;
endmodule
