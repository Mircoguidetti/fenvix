// Revisione gstack del codice, giro 6 (file e2.v del revisore): assegnamento usato come espressione in always @*
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] k; reg [3:0] m; always @* begin k = {a, 1'b0}; m = 4'b0; m[k] = 1'b1 ^ ((k += 2'd1) == 2'd1); end always @(posedge clk) begin y <= m[0] ^ m[2]; z <= m[1] ^ m[3]; end
  assign y_o = y; assign r_o = z;
endmodule
