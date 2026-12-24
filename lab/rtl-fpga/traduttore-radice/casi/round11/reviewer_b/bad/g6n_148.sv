//C clk=2,clk2=2
module g6n_148(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [8:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [3:0] q2;
 always @(posedge v1) if ((sel ^ a[2])) q2 <= ({a, e[3:3]} + e);
 reg [3:0] m3 [0:7];
 always @(posedge clk2) begin if (a[2]) m3[e[2:0]] <= ({a, e[3:3]} ^ {a, e[3:3]}); if ((sel ^ e[1])) m3[a[2:0]] <= d; end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m3[k] <= 0;  end else m3[a[2:0]] <= e;
 wire [3:0] r6 = m3[d[2:0]];
 assign o = {v1, q2, r6};
endmodule
