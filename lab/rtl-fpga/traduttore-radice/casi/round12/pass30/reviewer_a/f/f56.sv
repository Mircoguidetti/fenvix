module f56(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[4:2], f[1:0]} = x + 5'd1; end 2'd1: begin f[0] = ^x; for (i = 1; i < 5; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: begin f[0] = ^x; for (i = 1; i < 5; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) for (i = 0; i < 5; i = i + 1) t[i] = x[4-i]; else begin t[4:4] = x[0:0]; t[3:0] = ~x[3:0]; end g = t << 1; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; begin o[4:4] = x[0:0]; o[3:0] = ~x[3:0]; end endtask
  reg [4:0] h;
  assign w = f(~a,b[0]) * 3;
  always @(posedge clk) begin y <= f(~a,b[0]) + 1; if (b[2]) z <= f(a,1'b1) >> b[1:0]; k(a, b[1], h); q <= h >> 1; end
endmodule
