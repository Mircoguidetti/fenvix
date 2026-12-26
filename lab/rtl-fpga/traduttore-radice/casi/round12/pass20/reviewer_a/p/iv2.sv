module u #(parameter R = 1)(input clk, input [7:0] x, input c, output reg [7:0] q); initial q = R; always_ff @(posedge clk) if (c) q <= x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(3) i(clk, a, c, o[7:0]); u #(4) j(clk, a, c, o[15:8]); assign o[31:16] = 0; logic [7:0] z = 3, y = 4; always_ff @(posedge clk) if (c) begin z <= a; y <= a; end assign e = {y, z};
endmodule
