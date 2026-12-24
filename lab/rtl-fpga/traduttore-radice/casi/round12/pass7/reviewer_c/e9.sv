module e9(input clk, input [2:0] i, j, input [3:0] a, b, input en, output logic [3:0][1:0][3:0] m[2], output [3:0] o);
  always_ff @(posedge clk) m[i[2]][i[1:0]][0] <= a;
  always_ff @(posedge clk) if (en) m[j[2]][j[1:0]][1] <= b;
  assign o = m[i[0]][j[1:0]][i[1]];
endmodule
