module ga7(input clk, input [7:0] a [2], input s, output logic [7:0] o [3], output logic [1:0][7:0] p);
 typedef logic [7:0] arr_t [2]; arr_t x, y2; always_ff @(posedge clk) begin x <= s ? a : y2; y2 <= x; end always_comb begin o[0] = x[0]; o[1:2] = x; p = {y2[1], a[0]}; end wire eq = x == y2;
endmodule
