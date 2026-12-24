module n3(input clk, input [2:0] i, k, input [2:0] j, l, input [3:0] a, b, input en, output logic [15:0] y, z);
  logic [15:0] m[5];
  always_ff @(posedge clk) begin if (en) m[i][3:0] <= a; m[k][7:4] <= b; end
  always_ff @(posedge clk) begin m[k][11:8] <= b; if (a[0]) m[i][15:12] <= a; end
  assign y = m[i]; assign z = m[k];
endmodule
