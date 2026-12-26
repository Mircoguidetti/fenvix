module f21(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[11:8] = x[3:0]; f[7:0] = ~x[7:0]; end end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin if (e) begin t[11:1] = x[10:0]; t[0:0] = ~x[0:0]; end else for (i = 0; i < 12; i = i + 1) t[i] = x[i] ^ e; g = f(t, e); end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; begin o[11:4] = x[7:0]; o[3:0] = ~x[3:0]; end endtask
  reg [11:0] h;
  assign w = {4'd0, f(a,b[1])};
  always @(posedge clk) begin y <= g(a,b[0]) - g(~a,1'b1); if (b[2]) z <= g(~a,b[0]) * 3; k(q, b[1], h); q <= h + 1; end
endmodule
