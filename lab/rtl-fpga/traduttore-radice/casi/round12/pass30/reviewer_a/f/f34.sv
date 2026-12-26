module f34(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function automatic [39:0] f(input [39:0] x, input e); integer i; begin f[39:2] = x[37:0]; f[1:0] = ~x[1:0]; end endfunction
  function automatic [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin {t[39:20], t[19:0]} = x + 40'd5; end end g = t; end endfunction
  task automatic k(input [39:0] x, input e, output [39:0] o); integer i; if (e) for (i = 0; i < 40; i = i + 1) o[i] = ^(x >> i); else for (i = 0; i < 40; i = i + 1) o[i] = x[i] ^ e; endtask
  reg [39:0] h;
  assign w = ^f(a,b[1]);
  always @(posedge clk) begin y <= g(~a,b[0]) % 7; z <= (f(a,1'b1) == f(q,b[1])); k(q, b[1], h); q <= h; end
endmodule
