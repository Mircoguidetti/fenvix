module t(input clk, input [7:0] d, input [1:0] a, input [1:0] b, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] m[4]; wire [7:0] w = m[b]; always @(posedge clk) begin m[a] = d; y <= w; z = w + 1; end endmodule
