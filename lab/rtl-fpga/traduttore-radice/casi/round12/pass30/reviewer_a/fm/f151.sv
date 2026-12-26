module f151(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end else f = x + 1; endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin {t[69:63], t[62:0]} = x + 70'd1; end g = f(t, e); end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; begin {o[69:37], o[36:0]} = x + 70'd2; end endtask
  reg [69:0] h;
  assign w = g(a,b[0]) % 7;
  always @(posedge clk) begin y <= &f(a ^ q,1'b1); if (b[2]) z <= f(~a,b[0]) >> b[1:0]; k(g(~a,b[0]), b[1], h); q <= h >> 1; end
endmodule
