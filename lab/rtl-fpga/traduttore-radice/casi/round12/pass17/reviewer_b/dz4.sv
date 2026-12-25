module sub4(input [7:0] v, input [3:0] i, input [15:0] w5, input [2:0] j, input signed [7:0] n, output [7:0] a, b, c, d, e, g);
  logic [7:0] m[5]; assign m = '{8'd1, 8'd2, 8'd3, 8'd4, 8'd5};
  assign a = v[i] + 8'd5;        // past the end
  assign b = {4'd0, v[i +: 4]} + 8'd5;
  assign c = m[j] + 8'd5;        // past the end of the array
  assign d = 8'sd0 ** n + 8'd5;  // 0 to a negative power
  assign e = (v[i] ? 8'd7 : 8'd9);
  assign g = (v % (j - 3'd6)) + 8'd5;
endmodule
module dz4(input clk, output [7:0] a, b, c, d, e, g);
  sub4 u(8'hf0, 4'd9, 16'd3, 3'd6, -8'sd1, a, b, c, d, e, g);
endmodule
