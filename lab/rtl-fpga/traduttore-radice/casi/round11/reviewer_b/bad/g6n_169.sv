//C clk=2,clk2=10@3
module g6n_169(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [6:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [5:0] m2 [0:3];
 always @(posedge clk) if (sel) m2[a[1:0]] <= {a, e[5:3]};
 always @(posedge clk2) begin if (~a[2]) m2[b[1:0]][2:0] <= e; if (e[1]) m2[b[1:0]][5:3] <= {a, e[5:3]}; end
 always @(posedge clk2) for (int i5 = 0; i5 < 4; i5++) if (e[i5 % 6]) m2[i5] <= (e + {a, e[5:3]}) + i5;
 wire [5:0] r6 = m2[d[1:0]];
 assign o = {v1, r6};
endmodule
