module f156(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end else f = ~x; endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin if (e) begin t[99:96] = x[3:0]; t[95:0] = ~x[95:0]; end else t = 0; g = f(t, e); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; case (x[1:0]) 2'd0: begin o[99:11] = x[88:0]; o[10:0] = ~x[10:0]; end 2'd1: begin o[99:18] = x[81:0]; o[17:0] = ~x[17:0]; end default: o = x; endcase endtask
  reg [99:0] h;
  assign w = (b[0] ? g(a,1'b1) : a);
  always @(posedge clk) begin y <= f(~a,1'b1) * 3; z <= f(q,b[1]) * 3; k(f(a,1'b1), b[1], h); q <= h + 1; end
endmodule
