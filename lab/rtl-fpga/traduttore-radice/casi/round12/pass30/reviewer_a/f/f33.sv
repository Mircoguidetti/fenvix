module f33(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function automatic [11:0] f(input [11:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end else begin f[11:11] = x[0:0]; f[10:0] = ~x[10:0]; end endfunction
  function automatic [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin case (x[1:0]) 2'd0: begin {t[11:8], t[7:0]} = x + 12'd4; end 2'd1: for (i = 0; i < 12; i = i + 1) t[i] = ^(x >> i); default: begin t[0] = ^x; for (i = 1; i < 12; i = i + 1) t[i] = t[i-1] ^ x[i]; end endcase g = f(t, e); end endfunction
  task automatic k(input [11:0] x, input e, output [11:0] o); integer i; begin {o[11:5], o[4:0]} = x + 12'd5; end endtask
  reg [11:0] h;
  assign w = f(a,b[0]) - f(a ^ q,b[0]);
  always @(posedge clk) begin y <= f(a ^ q,b[1]) >> 1; z <= f(a ^ q,1'b1); k(q, b[1], h); q <= h + 1; end
endmodule
