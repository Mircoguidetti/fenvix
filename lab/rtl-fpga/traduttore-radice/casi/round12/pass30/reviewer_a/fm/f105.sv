module f105(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function automatic [39:0] f(input [39:0] x, input e); integer i; for (i = 0; i < 40; i = i + 1) f[i] = x[i] ^ e; endfunction
  function automatic [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[0] = ^x; for (i = 1; i < 40; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: t = ~x; endcase g = t; end endfunction
  task automatic k(input [39:0] x, input e, output [39:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) begin {o[39:25], o[24:0]} = x + 40'd7; end end endtask
  reg [39:0] h;
  assign w = {4'd0, g(~a,1'b1)};
  always @(posedge clk) begin y <= {4'd0, g(~a,1'b1)}; if (b[2]) z <= g(a ^ q,1'b1); k(f(~a,b[0]), b[1], h); q <= h + 1; end
endmodule
