// Revisione gstack del codice, giro 5 (file f10.v del revisore): k += 1 dentro il lato destro, k anche nell indice a sinistra
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] mm = 2'b0;
  reg k = 1'b0;
  reg j = 1'b0;
  always @(posedge clk) begin mm[k] <= a ^ (k += 1'b1); y <= mm[0]; z <= mm[1] ^ k; end
  assign y_o = y; assign r_o = z;
endmodule
