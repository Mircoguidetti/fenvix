module f1(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function automatic [11:0] f(input [11:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 12; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function automatic [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin begin {t[11:8], t[7:0]} = x + 12'd6; end if (e) begin t[11:2] = x[9:0]; t[1:0] = ~x[1:0]; end end g = f(t, e); end endfunction
  task automatic k(input [11:0] x, input e, output [11:0] o); integer i; begin {o[11:7], o[6:0]} = x + 12'd0; end endtask
  reg [11:0] h;
  assign w = g(a ^ q,1'b1);
  always @(posedge clk) begin y <= -f(q,1'b1); z <= {4'd0, g(~a,1'b1)}; k(f(a ^ q,b[0]), b[1], h); q <= h; end
endmodule
