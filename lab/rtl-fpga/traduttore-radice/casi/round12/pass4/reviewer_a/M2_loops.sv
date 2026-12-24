module cnts(input clk, input [3:0] we, input [7:0] d, output logic [3:0][7:0] q); always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (we[i]) q[i] <= q[i] + d; endmodule
module shr(input clk, input d, output logic [7:0] q); always_ff @(posedge clk) begin q[0] <= d; for (int i = 1; i < 8; i++) q[i] <= q[i-1]; end endmodule
module rr4(input clk, rst, input [3:0] r, output logic [3:0] g); logic [1:0] p; always_comb begin g = 0; for (int i = 0; i < 4; i++) if (r[2'(p + i)] && g == 0) g[2'(p + i)] = 1; end always_ff @(posedge clk) if (rst) p <= 0; else for (int i = 0; i < 4; i++) if (g[i]) p <= i + 1; endmodule
module shr65(input clk, input d, output logic [79:0] q); always_ff @(posedge clk) begin q[0] <= d; for (int i = 1; i < 80; i++) q[i] <= q[i-1]; end endmodule
module shr32(input clk, input d, output logic [63:0] q); always_ff @(posedge clk) begin q[0] <= d; for (int i = 1; i < 64; i++) q[i] <= q[i-1]; end endmodule
module gen4(input clk, input [3:0] we, input [7:0] d, output logic [3:0][7:0] q); for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) if (we[i]) q[i] <= q[i] + d; endmodule
module en8(input clk, input [7:0] be, input [63:0] d, output logic [63:0] q); always_ff @(posedge clk) for (int i = 0; i < 8; i++) if (be[i]) q[8*i +: 8] <= d[8*i +: 8]; endmodule
module sync(input clk, input rst_n, input [2:0] d, output logic [2:0] q, output logic any); logic [2:0][2:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else for (int i = 0; i < 3; i++) s[i] <= i == 0 ? d : s[i-1]; assign q = s[2]; assign any = |s; endmodule
