// input loop sampled inside_now =
module case_10410529(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg dw = 0; always @(posedge clk) dw = ~dw;
  always @(posedge dw) begin y = $sampled(x); z = $sampled(t); end
  wire s = en; wire [3:0] w = d;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule

module m2(input clk, input en, sel, input [3:0] d, output [3:0] o,q, output [6:0] p,r); case_10410529 a(.clk(clk),.clk2(1'h0),.rst_n(1'h1),.en(en),.sel(sel),.d(d),.e(4'h9),.o(q),.p(r)); case_10410529 b(.clk(clk),.clk2(1'h0),.rst_n(1'h1),.en(1'h1),.sel(1'h0),.d(4'h8),.e(4'h9),.o(o),.p(p)); endmodule