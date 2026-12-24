module jump_inside(input clk, input [7:0] d, input [7:0] e, output reg [7:0] y, output reg [7:0] z, output reg [7:0] q);
  function automatic [7:0] f(input [7:0] a, input [7:0] b); if (a[0]) begin if (b[0]) return a; f = 8'd3; end else begin if (b[1]) return b; if (b[2]) begin if (a[3]) return 8'd9; f = 8'd4; end end if (a[4]) return f + a; f = f ^ b; endfunction
  always @(posedge clk) begin begin : top y = 0; if (d[0]) begin if (d[1]) disable top; y = 1; end else begin if (e[1]) disable top; y = 2; end y = y + e; end z <= y; q <= f(d, e); end
endmodule
