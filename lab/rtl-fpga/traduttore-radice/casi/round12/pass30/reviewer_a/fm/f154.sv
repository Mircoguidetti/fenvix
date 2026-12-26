module f154(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[23:15] = x[8:0]; f[14:0] = ~x[14:0]; end if (e) for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin begin {t[23:21], t[20:0]} = x + 24'd0; end if (e) begin {t[23:17], t[16:0]} = x + 24'd0; end end g = f(t, e); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin begin {o[23:15], o[14:0]} = x + 24'd1; end if (e) begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [23:0] h;
  assign w = &f(a,b[1]);
  always @(posedge clk) begin y <= {4'd0, g(~a,b[0])}; z <= -g(a ^ q,b[0]); k(g(~a,b[0]), b[1], h); q <= h; end
endmodule
