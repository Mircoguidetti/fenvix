module n1(input clk, input [1:0] i, k, input [2:0] j, l, input a, b, en, output logic [7:0] y, z);
  logic [7:0] m[8];
  always_ff @(posedge clk) if (en) m[{1'b0,i}][j] <= a;
  always_ff @(posedge clk) m[{1'b1,k}][l] <= b;
  assign y = m[{a,i}]; assign z = m[{b,k}];
endmodule
