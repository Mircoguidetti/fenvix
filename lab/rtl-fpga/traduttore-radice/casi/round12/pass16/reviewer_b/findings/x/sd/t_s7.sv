module sub(input clk, input en, output reg q); initial q = 1; always @(posedge clk) if (en) q <= ~q; endmodule
module t_s7(input clk, input [3:0] a, output logic [3:0] y); logic l; initial l = 1; always_latch if (clk) l = a[0]; wire [3:0] w = {4{l}} ^ 4'd6; always_ff @(posedge w[0] or negedge w[1]) y <= y + 3; endmodule
