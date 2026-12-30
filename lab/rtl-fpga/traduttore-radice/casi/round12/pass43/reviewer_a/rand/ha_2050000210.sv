module case_2050000210(input clk, rst, input [3:0] we, f, input [3:0][0:0] be, input [3:0][2:0] wa, input [3:0][7:0] wd, input [2:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [15:0] ko, output [2:0] lo);
 logic [7:0] m [8];
 logic [7:0] s;
 logic [3:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<4;p++) begin: g0 wire [7:0] h = wd[p] ^ d; always_ff @(posedge clk) begin s <= s; end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
