module t(input clk, input [255:0] a, b, input [7:0] d, output logic [7:0] y);
  wire [255:0] w = (a + b) - b + (a ^ b) * 3; 
  always @(w) y = d;
endmodule
