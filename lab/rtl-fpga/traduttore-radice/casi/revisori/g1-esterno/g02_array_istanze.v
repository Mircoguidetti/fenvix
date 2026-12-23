module s(input clk, input we, input a, output o); reg h = 1; always @(posedge clk) if (we) h <= a; assign o = h; endmodule
module q(input clk, input we, input [3:0] a, output [3:0] o);
  s u [3:0] (.clk(clk), .we(we), .a(a), .o(o));
endmodule
