module case_2050000160(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][1:0] wa, input [2:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [3]; logic [7:0] ud [3]; always_comb for (int i=0;i<3;i++) begin ua[i] = wa[i]; ud[i] = wd[2-i]; end
 for (genvar p=0;p<3;p++) begin: g0 wire [7:0] h = wd[p] ^ d; always_ff @(posedge clk or posedge rst) begin if (rst) begin k[p] <= 0; end else begin if (we[p] && p != 1) begin m[wa[p]] <= s; for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; end else begin for (int b=0;b<1;b++) if (be[p][b]) m[ua[p]][8*b+:8] <= d[7:0]; m[wa[p]] <= (d + 8'(p)); end end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
