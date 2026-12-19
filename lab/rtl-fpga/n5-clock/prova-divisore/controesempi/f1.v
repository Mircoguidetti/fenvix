// Revisione gstack del codice, giro 6 (file f1.v del revisore): funzione che scrive k del modulo, chiamata nell'istruzione che legge k nell'indice
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] k = 2'd0; reg [3:0] mm = 4'd0; function bit g(input x); k = k + 2'd1; g = x; endfunction always @(posedge clk) begin mm[k] <= g(a); y <= mm[0] ^ mm[2]; z <= mm[1] ^ mm[3]; end
  assign y_o = y; assign r_o = z;
endmodule
