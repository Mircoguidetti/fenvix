module s1(input clk, input rst, input [15:0] v, input [15:0][7:0] ix, input [15:0][3:0] inc, input [7:0] ra, output logic [15:0] q);
 logic [15:0] b [256]; // histogram, 16 lanes in the same cycle
 always_ff @(posedge clk) begin logic [15:0] n [256]; n = b; for (int i = 0; i < 16; i++) if (v[i]) n[ix[i]] = n[ix[i]] + 16'(inc[i]); if (rst) b <= '{default:0}; else b <= n; q <= b[ra]; end
endmodule