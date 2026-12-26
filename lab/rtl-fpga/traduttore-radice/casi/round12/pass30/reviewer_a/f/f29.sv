module f29(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 11; i = i + 1) f[i] = ^(x >> i); 2'd1: begin {f[10:7], f[6:0]} = x + 11'd0; end default: for (i = 0; i < 11; i = i + 1) f[i] = ^(x >> i); endcase endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin if (e) begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end else begin {t[10:6], t[5:0]} = x + 11'd8; end g = f(t, e); end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin {o[10:3], o[2:0]} = x + 11'd3; end else begin {o[10:7], o[6:0]} = x + 11'd8; end endtask
  reg [10:0] h;
  assign w = (f(q,b[1]) == g(~a,b[1]));
  always @(posedge clk) begin y <= g(q,1'b1) - g(~a,1'b1); z <= g(~a,b[1]) >> b[1:0]; k(q, b[1], h); q <= h; end
endmodule
