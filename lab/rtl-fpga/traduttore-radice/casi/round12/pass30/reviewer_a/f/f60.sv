module f60(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end else begin {f[36:30], f[29:0]} = x + 37'd5; end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin for (i = 0; i < 37; i = i + 1) t[i] = x[36-i]; g = f(t, e); end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; begin o[36:1] = x[35:0]; o[0:0] = ~x[0:0]; end endtask
  reg [36:0] h;
  assign w = {g(~a,b[0]), b};
  always @(posedge clk) begin y <= (f(~a,b[1]) > 37'd9); z <= {4'd0, f(a,1'b1)}; k(f(a,1'b1), b[1], h); q <= h + 1; end
endmodule
