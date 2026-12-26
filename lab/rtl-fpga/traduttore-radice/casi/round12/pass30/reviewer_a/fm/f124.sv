module f124(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function automatic [36:0] f(input [36:0] x, input e); integer i; begin f[36:4] = x[32:0]; f[3:0] = ~x[3:0]; end endfunction
  function automatic [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 37; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) for (i = 0; i < 37; i = i + 1) t[i] = x[36-i]; end g = f(t, e); end endfunction
  task automatic k(input [36:0] x, input e, output [36:0] o); integer i; case (x[1:0]) 2'd0: begin {o[36:2], o[1:0]} = x + 37'd8; end 2'd1: begin {o[36:28], o[27:0]} = x + 37'd0; end default: o = ~x; endcase endtask
  reg [36:0] h;
  assign w = (b[0] ? f(a,b[1]) : a);
  always @(posedge clk) begin y <= g(q,b[0]); if (b[2]) z <= &f(q,b[0]); k(q, b[1], h); q <= h >> 1; end
endmodule
