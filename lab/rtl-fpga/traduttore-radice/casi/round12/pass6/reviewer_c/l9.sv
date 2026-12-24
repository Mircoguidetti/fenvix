module l9(input clk, input [7:0] d, input [2:0] i, input rst, output logic [23:0] o, output logic [7:0] p);
  logic [7:0] m[3]; logic [2:0] j;
  always_ff @(posedge clk) begin j = i + 1; m[j[1:0]] <= d; p[j] <= d[i]; p[j +: 2] <= d[1:0]; p[7-i -: 3] <= d[4:2]; end
  assign o = {m[0],m[1],m[2]};
endmodule
