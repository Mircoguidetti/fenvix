module f58(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; if (e) for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); else begin {f[23:12], f[11:0]} = x + 24'd4; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin {t[23:20], t[19:0]} = x + 24'd6; end 2'd1: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: for (i = 0; i < 24; i = i + 1) t[i] = ^(x >> i); endcase g = t ^ (t >> 1); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; begin for (i = 0; i < 24; i = i + 1) o[i] = x[i] ^ e; if (e) begin {o[23:22], o[21:0]} = x + 24'd5; end end endtask
  reg [23:0] h;
  assign w = f(a,1'b1) >> 1;
  always @(posedge clk) begin y <= $signed(f(a,b[0])); z <= ^g(a ^ q,1'b1); k(a, b[1], h); q <= h; end
endmodule
