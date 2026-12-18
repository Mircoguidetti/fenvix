// Revisione gstack del codice, giro 4: ++ nell'indice di un argomento output di una function void, mm e k solo nel blocco
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, y = 1'b0, z = 1'b0;
  reg [1:0] mm = 2'b0;
  reg k = 1'b0;
  function automatic void setv(output logic o, input logic i); o = i; endfunction
  always @(posedge clk) r1 <= a;
  always @(posedge clk) begin setv(mm[k++], a ^ r1); y <= mm[0]; z <= mm[1] ^ k; end
  assign y_o = y; assign r_o = z;
endmodule
