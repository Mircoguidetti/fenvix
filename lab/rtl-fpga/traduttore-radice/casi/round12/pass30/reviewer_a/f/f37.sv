module f37(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin {t[10:10], t[9:0]} = x + 11'd4; end g = f(t, e); end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; begin begin {o[10:3], o[2:0]} = x + 11'd0; end if (e) for (i = 0; i < 11; i = i + 1) o[i] = x[10-i]; end endtask
  reg [10:0] h;
  assign w = g(a ^ q,1'b1) % 7;
  always @(posedge clk) begin y <= (b[0] ? f(a,b[0]) : a); z <= (f(a,b[0]) > 11'd9); k(a, b[1], h); q <= h; end
endmodule
