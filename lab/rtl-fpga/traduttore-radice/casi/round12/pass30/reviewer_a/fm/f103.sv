module f103(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; if (e) for (i = 0; i < 100; i = i + 1) f[i] = x[i] ^ e; else f = x; endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin begin {t[99:44], t[43:0]} = x + 100'd1; end if (e) begin {t[99:11], t[10:0]} = x + 100'd2; end end g = t ^ (t >> 1); end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; for (i = 0; i < 100; i = i + 1) o[i] = x[99-i]; endtask
  reg [99:0] h;
  assign w = f(a ^ q,b[0]) >> b[1:0];
  always @(posedge clk) begin y <= &f(q,b[1]); if (b[2]) z <= (b[0] ? f(q,b[0]) : a); k(q, b[1], h); q <= h >> 1; end
endmodule
