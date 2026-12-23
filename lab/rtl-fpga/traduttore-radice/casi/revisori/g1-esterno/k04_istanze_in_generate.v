module s #(parameter V=0)(input clk, input we, input [3:0] a, output [3:0] o);
  reg [3:0] h = V; always @(posedge clk) if (we) h <= a; assign o = h;
endmodule
module q(input clk, input we, input [3:0] a, output [3:0] o, output [3:0] p);
  wire [3:0] c [0:2]; assign c[0] = a;
  genvar i; generate for (i=0;i<2;i=i+1) begin : g s #(.V(i+4)) u(clk, we, c[i], c[i+1]); end endgenerate
  assign o = c[2]; assign p = c[1];
endmodule
