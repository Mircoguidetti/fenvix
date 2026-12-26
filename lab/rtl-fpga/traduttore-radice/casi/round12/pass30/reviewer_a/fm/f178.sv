module f178(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; begin begin f[10:6] = x[4:0]; f[5:0] = ~x[5:0]; end if (e) begin {f[10:5], f[4:0]} = x + 11'd2; end end endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin {t[10:4], t[3:0]} = x + 11'd8; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; case (x[1:0]) 2'd0: begin {o[10:4], o[3:0]} = x + 11'd2; end 2'd1: begin {o[10:8], o[7:0]} = x + 11'd1; end default: o = x; endcase endtask
  reg [10:0] h;
  assign w = f(a,b[1]);
  always @(posedge clk) begin y <= {4'd0, g(a ^ q,1'b1)}; if (b[2]) z <= g(~a,b[0]); k(g(a ^ q,1'b1), b[1], h); q <= h + 1; end
endmodule
