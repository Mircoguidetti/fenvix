module f25(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function [69:0] f(input [69:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 70; i = i + 1) f[i] = f[i-1] ^ x[i]; end else for (i = 0; i < 70; i = i + 1) f[i] = x[69-i]; endfunction
  function [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin case (x[1:0]) 2'd0: begin {t[69:13], t[12:0]} = x + 70'd1; end 2'd1: begin t[69:66] = x[3:0]; t[65:0] = ~x[65:0]; end default: begin t[0] = ^x; for (i = 1; i < 70; i = i + 1) t[i] = t[i-1] ^ x[i]; end endcase g = ~t; end endfunction
  task k(input [69:0] x, input e, output [69:0] o); integer i; case (x[1:0]) 2'd0: begin {o[69:68], o[67:0]} = x + 70'd1; end 2'd1: for (i = 0; i < 70; i = i + 1) o[i] = ^(x >> i); default: begin o[0] = ^x; for (i = 1; i < 70; i = i + 1) o[i] = o[i-1] ^ x[i]; end endcase endtask
  reg [69:0] h;
  assign w = f(q,b[0]) + 1;
  always @(posedge clk) begin y <= &f(a,1'b1); if (b[2]) z <= g(a,b[1]) / 3; k(q, b[1], h); q <= h >> 1; end
endmodule
