module b6(input clk, input [3:0] a, output logic [3:0] y, z);
  logic one = 1; 
  always @(posedge one) y = 4'd5;
  always @(one) z = 4'd6;
endmodule
