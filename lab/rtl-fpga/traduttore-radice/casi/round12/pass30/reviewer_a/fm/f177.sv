module f177(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[23:23] = x[0:0]; f[22:0] = ~x[22:0]; end if (e) begin {f[23:2], f[1:0]} = x + 24'd6; end end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; default: t = x + 1; endcase g = f(t, e); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: begin {o[23:13], o[12:0]} = x + 24'd1; end 2'd1: for (i = 0; i < 24; i = i + 1) o[i] = x[23-i]; default: o = x + 1; endcase endtask
  reg [23:0] h;
  assign w = (b[0] ? f(q,b[0]) : a);
  always @(posedge clk) begin y <= g(a ^ q,1'b1) - g(~a,1'b1); z <= f(q,b[0]) - f(a,b[1]); k(g(a ^ q,b[1]), b[1], h); q <= h >> 1; end
endmodule
