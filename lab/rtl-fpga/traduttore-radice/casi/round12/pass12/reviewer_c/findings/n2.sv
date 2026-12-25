module n2(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] p [100];
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) begin p[i] <= p[i] + d; if (h) p[i][3:0] <= p[(i+1)%100][3:0]; end
  assign y = p[k]; assign z = p[1];
endmodule
