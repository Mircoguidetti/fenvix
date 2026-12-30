module case_2050000226(input clk, rst, input [3:0] we, f, input [3:0][3:0] be, input [3:0][2:0] wa, input [3:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [15:0] ko, output [2:0] lo);
 logic [7:0][31:0] m;
 logic [31:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<4;p++) begin: g0 always_ff @(posedge clk) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; s <= s; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
