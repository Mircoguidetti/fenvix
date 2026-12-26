module f127(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; for (i = 0; i < 5; i = i + 1) f[i] = ^(x >> i); endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) begin {t[4:2], t[1:0]} = x + 5'd4; end else t = x + 1; g = f(t, e); end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [4:0] h;
  assign w = (b[0] ? f(q,b[0]) : a);
  always @(posedge clk) begin y <= &g(a ^ q,b[0]); z <= $signed(g(~a,b[1])); k(q, b[1], h); q <= h >> 1; end
endmodule
