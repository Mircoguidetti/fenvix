module d5(input logic clk, input logic [7:0] a, input logic [6:0] s, output logic [7:0] y);
  logic [7:0] d [80]; assign d[0] = a; for (genvar i=1;i<80;i++) always_ff @(posedge clk) d[i] <= d[i-1]; assign y = d[s];
endmodule
