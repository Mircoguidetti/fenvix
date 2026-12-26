
module kid5(input clk, input logic [3:0] i, input logic en = 1'b1, output logic [3:0] o); always_ff @(posedge clk) if (en) o <= i; endmodule
module t_idx(input clk, input [15:0] a, input [3:0] en, output [15:0] y1, output logic [15:0] e1); kid5 k[3:0] (.clk(clk), .i(a), .en(en), .o(y1)); always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (en[i]) e1[i*4 +: 4] <= a[i*4 +: 4]; endmodule
