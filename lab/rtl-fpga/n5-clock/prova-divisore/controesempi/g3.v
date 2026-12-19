// Revisione gstack del codice, giro 5 (file g3.v del revisore): ++ su un registro di 1 bit, k solo nel blocco
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg k = 1'b0;
  always @(posedge clk) begin k++; y <= a ^ k; z <= k; end
  assign y_o = y; assign r_o = z;
endmodule
