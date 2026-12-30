// ping-pong buffer byte enable registered out
module bank #(parameter D = 16, W = 32)(input clk, input ce, we, input [W/8-1:0] be, input [$clog2(D)-1:0] ad, input [W-1:0] di, output logic [W-1:0] q);
 logic [W/8-1:0][7:0] m [D];
 always_ff @(posedge clk) if (ce) begin if (we) begin for (int i = 0; i < W/8; i++) if (be[i]) m[ad][i] <= di[8*i +: 8]; end else q <= m[ad]; end
endmodule
module a03(input clk, rst_n, input wv, rv, sw, input [3:0] wa, ra, input [3:0] be, input [31:0] d, output logic [31:0] q, output logic qv);
 logic s, sq; logic [1:0][31:0] o; logic [1:0] ce, we; logic [1:0][3:0] ad;
 always_comb for (int i = 0; i < 2; i++) begin we[i] = wv && s == i; ce[i] = we[i] | (rv && s != i); ad[i] = we[i] ? wa : ra; end
 for (genvar i = 0; i < 2; i++) bank u(.clk, .ce(ce[i]), .we(we[i]), .be, .ad(ad[i]), .di(d), .q(o[i]));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {s, sq, qv} <= '0; else begin s <= s ^ sw; sq <= ~s; qv <= rv; end
 assign q = o[sq];
endmodule
