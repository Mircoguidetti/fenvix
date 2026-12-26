module f50(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[99:89] = x[10:0]; f[88:0] = ~x[88:0]; end 2'd1: begin {f[99:99], f[98:0]} = x + 100'd5; end default: for (i = 0; i < 100; i = i + 1) f[i] = ^(x >> i); endcase endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin if (e) for (i = 0; i < 100; i = i + 1) t[i] = ^(x >> i); else for (i = 0; i < 100; i = i + 1) t[i] = ^(x >> i); g = t ^ (t >> 1); end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; if (e) for (i = 0; i < 100; i = i + 1) o[i] = x[i] ^ e; else begin {o[99:82], o[81:0]} = x + 100'd1; end endtask
  reg [99:0] h;
  assign w = {4'd0, f(a ^ q,1'b1)};
  always @(posedge clk) begin y <= {4'd0, f(q,b[1])}; if (b[2]) z <= g(~a,b[1]); k(g(q,1'b1), b[1], h); q <= h + 1; end
endmodule
