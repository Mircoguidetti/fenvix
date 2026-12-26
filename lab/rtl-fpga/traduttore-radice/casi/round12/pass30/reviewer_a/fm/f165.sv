module f165(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin for (i = 0; i < 5; i = i + 1) f[i] = x[4-i]; if (e) begin f[4:4] = x[0:0]; f[3:0] = ~x[3:0]; end end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin case (x[1:0]) 2'd0: begin {t[4:1], t[0:0]} = x + 5'd3; end 2'd1: for (i = 0; i < 5; i = i + 1) t[i] = x[i] ^ e; default: t = ~x; endcase g = ~t; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; begin for (i = 0; i < 5; i = i + 1) o[i] = x[i] ^ e; if (e) begin {o[4:2], o[1:0]} = x + 5'd1; end end endtask
  reg [4:0] h;
  assign w = g(q,1'b1) >> 1;
  always @(posedge clk) begin y <= g(~a,b[0]); if (b[2]) z <= f(~a,b[1]); k(a, b[1], h); q <= h; end
endmodule
