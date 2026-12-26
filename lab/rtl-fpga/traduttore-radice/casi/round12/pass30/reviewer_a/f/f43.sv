module f43(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; if (e) begin {f[4:3], f[2:0]} = x + 5'd1; end else begin {f[4:4], f[3:0]} = x + 5'd0; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin {t[4:2], t[1:0]} = x + 5'd0; end end g = t; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; begin {o[4:2], o[1:0]} = x + 5'd1; end endtask
  reg [4:0] h;
  assign w = f(q,b[0]) + 1;
  always @(posedge clk) begin y <= f(~a,b[0]) + 1; z <= (g(a ^ q,b[1]) > 5'd9); k(g(~a,1'b1), b[1], h); q <= h + 1; end
endmodule
