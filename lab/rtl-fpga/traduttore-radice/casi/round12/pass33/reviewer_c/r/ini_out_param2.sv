module r #(parameter I = 0)(input clk, input [3:0] d, output reg [3:0] q); initial q = I; always @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output [3:0] q, output [3:0] z); logic [3:0] m [0:2]; assign m[0] = d; for (genvar i = 0; i < 2; i++) r #(i + 1) a(clk, m[i], m[i+1]); assign q = m[2]; assign z = m[1]; endmodule
