module f3(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end else begin {f[23:21], f[20:0]} = x + 24'd1; end endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin {t[23:9], t[8:0]} = x + 24'd8; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin {o[23:18], o[17:0]} = x + 24'd8; end else begin {o[23:13], o[12:0]} = x + 24'd2; end endtask
  reg [23:0] h;
  assign w = f(~a,1'b1) + 1;
  always @(posedge clk) begin y <= g(a,b[1]) / 3; z <= (g(a,b[0]) == f(q,b[0])); k(q, b[1], h); q <= h >> 1; end
endmodule
