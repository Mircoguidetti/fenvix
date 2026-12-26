module f167(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[23:11], f[10:0]} = x + 24'd1; end 2'd1: for (i = 0; i < 24; i = i + 1) f[i] = x[i] ^ e; default: f = 0; endcase endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin if (e) for (i = 0; i < 24; i = i + 1) t[i] = x[23-i]; else t = x; g = t ^ (t >> 1); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: begin {o[23:2], o[1:0]} = x + 24'd8; end 2'd1: begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = x; endcase endtask
  reg [23:0] h;
  assign w = f(a,b[0]) - f(a ^ q,b[1]);
  always @(posedge clk) begin y <= (f(a ^ q,1'b1) > 24'd9); if (b[2]) z <= &g(~a,1'b1); k(q, b[1], h); q <= h + 1; end
endmodule
