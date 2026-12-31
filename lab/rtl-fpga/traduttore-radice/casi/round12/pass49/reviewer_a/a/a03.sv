//TOP t
// two generate processes writing overlapping lanes in same clock (last wins), in array
module t(input clk, input [1:0] s [2], input [1:0] row, input [1:0] we, input [31:0] d [2], output logic [127:0] y, output logic [127:0] w);
  logic [127:0] m [4];
  always_ff @(posedge clk) if (we[0]) m[row][{s[0],5'd0} +: 32] <= d[0];
  always_ff @(posedge clk) if (we[1]) m[row][{s[1],5'd0} +: 32] <= d[1];
  logic [127:0] c [2];
  always_ff @(posedge clk) if (we[0]) c[0][{s[0],5'd0} +: 32] <= d[0];
  always_ff @(posedge clk) begin if (we[1]) c[0][{1'b0,s[1][0],5'd0} +: 32] <= d[1]; c[1] <= c[0]; end
  assign y = m[row]; assign w = c[1];
endmodule
