module f18(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[11:8] = x[3:0]; f[7:0] = ~x[7:0]; end end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin begin t[11:8] = x[3:0]; t[7:0] = ~x[7:0]; end if (e) begin t[0] = ^x; for (i = 1; i < 12; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t + x; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; if (e) begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end else begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [11:0] h;
  assign w = -f(~a,b[0]);
  always @(posedge clk) begin y <= (b[0] ? f(a ^ q,b[1]) : a); if (b[2]) z <= g(a ^ q,1'b1) >> 1; k(f(~a,1'b1), b[1], h); q <= h; end
endmodule
