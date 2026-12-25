module n1(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] p [100];
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) p[i] <= i == 0 ? d : p[i-1];
  assign y = p[k]; assign z = p[99];
endmodule
