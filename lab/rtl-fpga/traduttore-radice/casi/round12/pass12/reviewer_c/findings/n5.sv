module n5(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] p [128]; logic [99:0] sh;
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) begin sh[i] <= i == 0 ? h : sh[i-1]; p[i][i%8] <= sh[i]; end
  assign y = p[k]; assign z = sh[99:92];
endmodule
