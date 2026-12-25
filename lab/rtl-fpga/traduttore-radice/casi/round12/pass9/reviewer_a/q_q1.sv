module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] o);
typedef struct { logic [7:0] x; logic [3:0] y[2]; } s_t; s_t m[8];
always @(posedge clk) begin for (int i=0;i<8;i++) m[i] <= '{x:d+8'(i), y:'{default:d[3:0]}}; o <= m[a].x ^ 8'(m[a].y[1]); end endmodule
