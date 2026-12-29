//C clk=2
module c_x_jump_4(input clk, input a, b, c, d, input [1:0] s, input [0:0] i, j, input [3:0] x, y, output [31:0] o);
  logic [3:0] q [0:1]; logic [3:0] p [0:1]; logic [3:0] t [0:1]; logic [3:0] v; logic [3:0] y1;
  task automatic go; t[1] = y; return; if (b) begin v[0] = d; end q[1][1] <= a; if ((i == 0)) begin t[j][2] = b; t[j] = x; t[0] = x; end endtask
  always @(posedge clk) begin go(); y1 <= x ^ y; end
  assign o = {q[0], q[1], p[0], p[1], t[0], t[1], v, y1};
endmodule
