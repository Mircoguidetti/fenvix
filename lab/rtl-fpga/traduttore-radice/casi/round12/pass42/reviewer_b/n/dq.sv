module dq1(input logic clk, input logic wa, wb, input logic [3:0] aa, ab, input logic [1:0] ba, bb, input logic [1:0][7:0] da, db, output logic [15:0] qa, qb);
 logic [1:0][7:0] m [16];
 always @(posedge clk) begin for (int i = 0; i < 2; i++) if (wa && ba[i]) m[aa][i] <= da[i]; qa <= m[aa]; end
 always @(posedge clk) begin for (int i = 0; i < 2; i++) if (wb && bb[i]) m[ab][i] <= db[i]; qb <= m[ab]; end
endmodule
module dq2(input logic clk, input logic [1:0] we, input logic [1:0][3:0] ad, input logic [1:0][1:0] be, input logic [1:0][1:0][7:0] wd, output logic [1:0][15:0] rd);
 logic [1:0][7:0] m [16];
 for (genvar p = 0; p < 2; p++) always @(posedge clk) begin if (we[p] && be[p][0]) m[ad[p]][0] <= wd[p][0]; if (we[p] && be[p][1]) m[ad[p]][1] <= wd[p][1]; rd[p] <= m[ad[p]]; end
endmodule
module dq3(input logic clk, input logic wa, wb, input logic [3:0] aa, ab, input logic [1:0] ba, bb, input logic [1:0][7:0] da, db, output logic [15:0] qa, qb);
 logic [1:0][7:0] m [16];
 for (genvar i = 0; i < 2; i++) begin always @(posedge clk) if (wa && ba[i]) m[aa][i] <= da[i]; always @(posedge clk) if (wb && bb[i]) m[ab][i] <= db[i]; end
 always @(posedge clk) begin qa <= m[aa]; qb <= m[ab]; end
endmodule
module dq4(input logic clk, ck2, input logic wa, wb, input logic [3:0] aa, ab, input logic [1:0] ba, bb, input logic [1:0][7:0] da, db, output logic [15:0] qa, qb);
 logic [1:0][7:0] m [16];
 always @(posedge clk) begin for (int i = 0; i < 2; i++) if (wa && ba[i]) m[aa][i] <= da[i]; qa <= m[aa]; end
 always @(posedge ck2) begin for (int i = 0; i < 2; i++) if (wb && bb[i]) m[ab][i] <= db[i]; qb <= m[ab]; end
endmodule
module dq5(input logic clk, input logic wa, input logic [3:0] aa, ab, input logic [1:0] ba, input logic [1:0][7:0] da, output logic [15:0] qa, qb);
 logic [1:0][7:0] m [16];
 for (genvar i = 0; i < 2; i++) begin always @(posedge clk) if (wa && ba[i]) m[aa][i] <= da[i];  end
 always @(posedge clk) begin qa <= m[aa]; qb <= m[ab]; end
endmodule
