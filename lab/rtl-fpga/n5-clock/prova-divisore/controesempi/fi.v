// Revisione gstack del codice, giro 4: ++ nell'indice di un argomento inout di una function void
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, y = 1'b0, z = 1'b0;
  reg [1:0] mm = 2'b0;
  reg k = 1'b0;
  function automatic void flip(inout logic o, input logic i); o = o ^ i; endfunction
  always @(posedge clk) r1 <= a;
  always @(posedge clk) begin flip(mm[k++], a ^ r1); y <= mm[0]; z <= mm[1] ^ k; end
  assign y_o = y; assign r_o = z;
endmodule
