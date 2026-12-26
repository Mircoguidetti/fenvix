module f14(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; if (e) begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end else begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin {t[10:7], t[6:0]} = x + 11'd1; end end g = t + x; end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end else begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [10:0] h;
  assign w = f(~a,1'b1) - f(a,1'b1);
  always @(posedge clk) begin y <= {4'd0, f(a,b[1])}; if (b[2]) z <= (f(a,1'b1) == g(~a,b[1])); k(a, b[1], h); q <= h; end
endmodule
