module f149(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[10:3], f[2:0]} = x + 11'd2; end 2'd1: for (i = 0; i < 11; i = i + 1) f[i] = x[10-i]; default: f = x; endcase endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin for (i = 0; i < 11; i = i + 1) t[i] = ^(x >> i); if (e) for (i = 0; i < 11; i = i + 1) t[i] = ^(x >> i); end g = t ^ (t >> 1); end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; begin {o[10:2], o[1:0]} = x + 11'd2; end endtask
  reg [10:0] h;
  assign w = -f(q,b[1]);
  always @(posedge clk) begin y <= (b[0] ? f(a ^ q,b[0]) : a); if (b[2]) z <= f(~a,b[0]) >> 1; k(f(a,b[0]), b[1], h); q <= h >> 1; end
endmodule
