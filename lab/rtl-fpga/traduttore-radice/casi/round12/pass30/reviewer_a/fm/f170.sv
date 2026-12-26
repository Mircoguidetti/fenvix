module f170(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function automatic [39:0] f(input [39:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[0] = ^x; for (i = 1; i < 40; i = i + 1) f[i] = f[i-1] ^ x[i]; end 2'd1: begin f[39:21] = x[18:0]; f[20:0] = ~x[20:0]; end default: f = x + 1; endcase endfunction
  function automatic [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin begin t[39:1] = x[38:0]; t[0:0] = ~x[0:0]; end g = f(t, e); end endfunction
  task automatic k(input [39:0] x, input e, output [39:0] o); integer i; case (x[1:0]) 2'd0: begin {o[39:8], o[7:0]} = x + 40'd8; end 2'd1: begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = ~x; endcase endtask
  reg [39:0] h;
  assign w = f(~a,b[1]);
  always @(posedge clk) begin y <= g(a,1'b1); if (b[2]) z <= &g(a ^ q,b[0]); k(q, b[1], h); q <= h; end
endmodule
