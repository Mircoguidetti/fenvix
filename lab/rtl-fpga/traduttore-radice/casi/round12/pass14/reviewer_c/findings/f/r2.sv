module r2(input clk, c, input [7:0] a, b, output [7:0] o);
 logic [7:0] x0 = 0, q0; wire [7:0] w0 = x0 ^ a; always @(posedge clk) begin if (c) q0 <= w0; x0 = x0 ^ b; end assign o = q0;
endmodule
