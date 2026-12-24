module k3(input clk, input [3:0] a, input [1:0] i, output logic [7:0] y, z);
  logic [7:0] m [0:3];
  always @(posedge clk) m[i][a[2:0]] <= a[3];
  always @(posedge clk) z <= m[i] + a;
  always @(posedge clk) begin m[a[1:0]][0] = 1; end
  assign y = m[a[1:0]];
endmodule
