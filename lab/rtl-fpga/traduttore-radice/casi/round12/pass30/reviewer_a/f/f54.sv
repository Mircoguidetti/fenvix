module f54(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[11:8], f[7:0]} = x + 12'd6; end 2'd1: begin f[11:8] = x[3:0]; f[7:0] = ~x[7:0]; end default: begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin begin t[11:4] = x[7:0]; t[3:0] = ~x[3:0]; end if (e) for (i = 0; i < 12; i = i + 1) t[i] = x[i] ^ e; end g = f(t, e); end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [11:0] h;
  assign w = g(q,b[1]) + 1;
  always @(posedge clk) begin y <= {g(a,b[1]), b}; if (b[2]) z <= $signed(f(a,1'b1)); k(a, b[1], h); q <= h; end
endmodule
