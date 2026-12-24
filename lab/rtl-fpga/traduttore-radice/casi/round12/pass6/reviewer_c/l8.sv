module l8(input clk, input [3:0] d, input [2:0] i, input rst, output logic [23:0] o);
  logic [7:0] m[3];
  always_ff @(posedge clk) begin m[i[1:0]][i] <= d[0]; end
  assign o = {m[0],m[1],m[2]};
endmodule
