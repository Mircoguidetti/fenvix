module f49(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; begin for (i = 0; i < 11; i = i + 1) f[i] = x[i] ^ e; if (e) for (i = 0; i < 11; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin case (x[1:0]) 2'd0: begin t[10:8] = x[2:0]; t[7:0] = ~x[7:0]; end 2'd1: for (i = 0; i < 11; i = i + 1) t[i] = x[i] ^ e; default: begin t[10:10] = x[0:0]; t[9:0] = ~x[9:0]; end endcase g = t + x; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; case (x[1:0]) 2'd0: begin {o[10:1], o[0:0]} = x + 11'd3; end 2'd1: begin o[10:2] = x[8:0]; o[1:0] = ~x[1:0]; end default: begin {o[10:7], o[6:0]} = x + 11'd5; end endcase endtask
  reg [10:0] h;
  assign w = g(a ^ q,1'b1) * 3;
  always @(posedge clk) begin y <= -g(a ^ q,b[0]); if (b[2]) z <= g(a ^ q,1'b1) * 3; k(f(a ^ q,1'b1), b[1], h); q <= h + 1; end
endmodule
