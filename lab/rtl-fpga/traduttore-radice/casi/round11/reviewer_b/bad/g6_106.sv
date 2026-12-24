//C clk=2
module g6_106(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [16:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [7:0] m2 [0:7][0:1];
 always @(posedge clk iff (e[1] | d[0])) if (e[1]) m2[d[2:0]][en] <= {a, e[7:3]};
 always @(posedge clk) if (~v1) m2[e[2:0]][d[0]] <= e;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m2[k][0] <= 0; for (int k = 0; k < 8; k++) m2[k][1] <= 0; end else if (en) m2[a[2:0]][en] <= {a, e[7:3]};
 wire [7:0] r6 = m2[d[2:0]][a[2]];
 reg [7:0] m7 [0:3];
 always @(posedge clk iff en) if (sel) m7[a[1:0]] <= e;
 always @(posedge v1 iff ~d[0]) begin if (v1) m7[d[1:0]][3:0] <= (d ^ e); if (~a[2]) m7[d[1:0]][7:4] <= (r6 & r6); end
 always @(negedge clk iff ~en) if (v1) m7[d[1:0]] <= r6;
 wire [7:0] r11 = m7[e[1:0]];
 assign o = {v1, r6, r11};
endmodule
