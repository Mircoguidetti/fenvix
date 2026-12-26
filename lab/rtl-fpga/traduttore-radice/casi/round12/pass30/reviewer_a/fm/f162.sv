module f162(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; if (e) begin f[4:4] = x[0:0]; f[3:0] = ~x[3:0]; end else f = 0; endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin case (x[1:0]) 2'd0: begin {t[4:4], t[3:0]} = x + 5'd0; end 2'd1: begin t[4:1] = x[3:0]; t[0:0] = ~x[0:0]; end default: t = 0; endcase g = t + x; end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; begin {o[4:1], o[0:0]} = x + 5'd4; end endtask
  reg [4:0] h;
  assign w = f(~a,b[1]);
  always @(posedge clk) begin y <= $signed(f(q,1'b1)); if (b[2]) z <= $signed(g(~a,1'b1)); k(q, b[1], h); q <= h >> 1; end
endmodule
