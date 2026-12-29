module m1(input clk, input in, input [7:0] a, b, output logic [4:0] v, output logic [7:0] c);
 assign v[0] = in; always_ff @(posedge clk) begin v[4:1] <= v[3:0]; c <= a * b == 8'h51 ? c + a : c + 1; end
endmodule
