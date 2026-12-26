
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4] = '{1, 2, 3, 4}; always_ff @(posedge clk) m[a[1:0]] <= m[a[3:2]]; assign o = m[2]; logic [31:0] n = 32'h04030201; always_ff @(posedge clk) n[a[1:0]*8 +: 8] <= n[a[3:2]*8 +: 8]; assign e = n[23:16];
endmodule
