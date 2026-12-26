module f55(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end else begin f[10:5] = x[5:0]; f[4:0] = ~x[4:0]; end endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end g = ~t; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; begin begin {o[10:9], o[8:0]} = x + 11'd6; end if (e) begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [10:0] h;
  assign w = ^f(a ^ q,b[0]);
  always @(posedge clk) begin y <= (f(a,1'b1) == g(~a,b[0])); if (b[2]) z <= f(a,b[1]) >> 1; k(f(~a,b[1]), b[1], h); q <= h + 1; end
endmodule
