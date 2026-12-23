module s #(parameter W=4, V=0)(input clk, input we, input [W-1:0] a, output [W-1:0] o);
  reg [W-1:0] h = V; always @(posedge clk) if (we) h <= a; assign o = h;
endmodule
module q(input clk, input we, input [7:0] a, output [7:0] o, output [3:0] p);
  genvar i; generate for (i=0;i<4;i=i+1) begin : g
    reg [1:0] h = i; always @(posedge clk) if (we) h <= a[2*i +: 2] ^ 2'd3; assign o[2*i +: 2] = h; end
    if (1) begin : z s #(.W(2),.V(2)) u(clk, we, a[1:0], p[1:0]); s #(.W(2),.V(1)) v(clk, we, a[3:2], p[3:2]); end
  endgenerate
endmodule
