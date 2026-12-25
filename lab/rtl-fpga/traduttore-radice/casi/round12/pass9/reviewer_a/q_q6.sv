module t(input clk, input rst, input [1:0] a, input [7:0] d, output logic [7:0] o);
logic [7:0] m[4][4];
always_ff @(posedge clk) begin if (rst) begin for (int i=0;i<4;i++) m[i] <= '{default:8'h0}; end else m[a][d[1:0]] <= d; o <= m[a][d[3:2]]; end endmodule
