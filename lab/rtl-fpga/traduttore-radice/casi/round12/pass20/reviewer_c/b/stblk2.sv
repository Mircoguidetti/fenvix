module t_stblk2(input clk, input [7:0] a, output logic [7:0] o);
 always_ff @(posedge clk) begin : b logic [7:0] n = 3; n = n + a; o <= n; end endmodule
