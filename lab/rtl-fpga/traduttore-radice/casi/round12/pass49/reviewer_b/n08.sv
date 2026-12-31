//T t
// the same written with a part at a place that changes and an unpacker
module t(input clk, input [8-1:0][7:0] s, input [8-1:0][3:0] l, output logic [8*8-1:0] o, output logic [8-1:0][7:0] u);
 localparam N = 8; logic [N*8+7:0] b; int p; always_comb begin b = '0; p = 0; for (int i = 0; i < N; i++) begin b[p +: 8] = b[p +: 8] | s[i]; p += l[i] > 8 ? 8 : l[i]; end end
 always_ff @(posedge clk) begin automatic int k = 0; o <= b; for (int i = 0; i < N; i++) begin u[i] <= b[k +: 8] & 8'((9'd1 << l[i]) - 1); k += l[i] > 8 ? 8 : l[i]; end end endmodule
