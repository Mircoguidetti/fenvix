// Revisione gstack del codice, giro 5 (file g8.v del revisore): k++ dentro il lato destro, k[0] nell indice a sinistra (k di 2 bit)
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] k = 2'b0; reg [1:0] mm = 2'b0;
  always @(posedge clk) begin mm[k[0]] <= a ^ (k++ == 2'd1); y <= mm[0]; z <= mm[1] ^ k[0]; end
  assign y_o = y; assign r_o = z;
endmodule
