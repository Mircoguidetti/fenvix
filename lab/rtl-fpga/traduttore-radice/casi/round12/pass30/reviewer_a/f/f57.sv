module f57(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin f[4:3] = x[1:0]; f[2:0] = ~x[2:0]; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin {t[4:1], t[0:0]} = x + 5'd2; end end g = ~t; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: begin {o[4:4], o[3:0]} = x + 5'd1; end 2'd1: begin {o[4:3], o[2:0]} = x + 5'd2; end default: begin o[4:2] = x[2:0]; o[1:0] = ~x[1:0]; end endcase endtask
  reg [4:0] h;
  assign w = &g(~a,1'b1);
  always @(posedge clk) begin y <= f(~a,b[1]) / 3; if (b[2]) z <= f(q,b[0]); k(q, b[1], h); q <= h; end
endmodule
