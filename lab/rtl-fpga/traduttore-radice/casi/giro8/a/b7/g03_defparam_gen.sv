module c #(parameter P = 1)(input [7:0] a, output [7:0] y); assign y = a + P; endmodule
module g03_defparam_gen(input clk, input [7:0] a, output reg [7:0] q); wire [7:0] y [0:1]; genvar i; generate for (i = 0; i < 2; i = i + 1) begin : g c u(a, y[i]); defparam u.P = i * 3 + 2; end endgenerate always @(posedge clk) q <= y[0] ^ {y[1], 1'b0};
endmodule
