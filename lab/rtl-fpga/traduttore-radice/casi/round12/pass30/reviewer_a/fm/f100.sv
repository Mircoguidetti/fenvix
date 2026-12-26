module f100(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin begin f[11:7] = x[4:0]; f[6:0] = ~x[6:0]; end if (e) begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin for (i = 0; i < 12; i = i + 1) t[i] = x[i] ^ e; g = f(t, e); end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 12; i = i + 1) o[i] = x[i] ^ e; 2'd1: begin o[11:6] = x[5:0]; o[5:0] = ~x[5:0]; end default: o = ~x; endcase endtask
  reg [11:0] h;
  assign w = ^g(~a,b[0]);
  always @(posedge clk) begin y <= g(a ^ q,b[1]) >> 1; z <= f(a,1'b1); k(f(~a,1'b1), b[1], h); q <= h >> 1; end
endmodule
