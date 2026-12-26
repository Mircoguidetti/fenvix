module f146(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 12; i = i + 1) f[i] = x[i] ^ e; 2'd1: begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end default: f = x + 1; endcase endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin t[11:11] = x[0:0]; t[10:0] = ~x[10:0]; end g = f(t, e); end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; case (x[1:0]) 2'd0: begin {o[11:3], o[2:0]} = x + 12'd4; end 2'd1: begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = x; endcase endtask
  reg [11:0] h;
  assign w = $signed(f(q,b[0]));
  always @(posedge clk) begin y <= {g(q,1'b1), b}; if (b[2]) z <= {f(~a,b[0]), b}; k(a, b[1], h); q <= h; end
endmodule
