module dp1(input logic clk, input logic wa, wb, input logic [3:0] aa, ab, input logic [7:0] da, db, output logic [7:0] qa, qb);
 logic [7:0] m [16];
 always_ff @(posedge clk) begin if (wa) m[aa] <= da; qa <= m[aa]; end
 always @(posedge clk) begin if (wb) m[ab] <= db; qb <= m[ab]; end
endmodule
module dp2(input logic clk, input logic [1:0] we, input logic [1:0][3:0] ad, input logic [1:0][7:0] wd, output logic [1:0][7:0] rd);
 logic [7:0] m [16];
 for (genvar p = 0; p < 2; p++) always @(posedge clk) begin if (we[p]) m[ad[p]] <= wd[p]; rd[p] <= m[ad[p]]; end
endmodule
module dp3(input logic clk, input logic [1:0] we, input logic [1:0][3:0] ad, input logic [1:0][1:0] be, input logic [1:0][1:0][7:0] wd, output logic [1:0][15:0] rd);
 logic [1:0][7:0] m [16];
 for (genvar p = 0; p < 2; p++) always @(posedge clk) begin for (int b = 0; b < 2; b++) if (we[p] && be[p][b]) m[ad[p]][b] <= wd[p][b]; rd[p] <= m[ad[p]]; end
endmodule
module dp4(input logic clk, input logic wa, wb, input logic [3:0] aa, ab, input logic [1:0] ba, bb, input logic [15:0] da, db, output logic [15:0] qa, qb);
 logic [15:0] m [16];
 always @(posedge clk) begin if (wa) begin if (ba[0]) m[aa][7:0] <= da[7:0]; if (ba[1]) m[aa][15:8] <= da[15:8]; end qa <= m[aa]; end
 always @(posedge clk) begin if (wb) begin if (bb[0]) m[ab][7:0] <= db[7:0]; if (bb[1]) m[ab][15:8] <= db[15:8]; end qb <= m[ab]; end
endmodule
