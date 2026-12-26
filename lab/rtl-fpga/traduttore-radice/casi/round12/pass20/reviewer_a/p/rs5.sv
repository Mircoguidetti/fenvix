
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [31:0] m [4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (a[i]) m[b[1:0]][8*i +: 8] <= w[8*i +: 8]; assign o = m[b[3:2]]; logic [7:0] n [16]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (a[i]) n[{b[1:0], 2'(i)}] <= w[8*i +: 8]; assign e = {n[{b[3:2], 2'd3}], n[{b[3:2], 2'd2}], n[{b[3:2], 2'd1}], n[{b[3:2], 2'd0}]};
endmodule
