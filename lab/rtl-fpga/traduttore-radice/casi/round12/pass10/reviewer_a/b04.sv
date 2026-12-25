module b04(input clk, input [2:0] a, output reg signed [31:0] t, output [31:0] u, output signed [63:0] v);
  wire signed [31:0] mn = 32'sh80000000, mo = -1;
  function signed [31:0] f(input signed [31:0] p, input signed [31:0] q); f = p / q; endfunction
  always @(posedge clk) t <= a[0] ? f(mn, mo) : f(mn, 32'sd3);
  assign u = f(32'sh80000000, a[1] ? -1 : 1);
  assign v = 64'sh8000000000000000 / $signed({64{a != 0}} | 64'd1);
endmodule
