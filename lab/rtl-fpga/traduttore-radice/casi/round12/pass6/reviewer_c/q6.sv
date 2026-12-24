module q6(input clk, input [7:0] a, input [2:0] i, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] v;
  always @(posedge clk) begin v[i[1:0]] = 1; if (a[0]) v[3:0] = ~v[3:0]; v[2'd2] = v[i[1:0]]; end
  always @(posedge clk) begin v[4 + i[1:0]] = a[1]; v[7:4] = v[7:4] + a[5:2]; end
  always @(posedge clk) y <= {v[3:0], v[7:4]};
  assign z = v;
endmodule
