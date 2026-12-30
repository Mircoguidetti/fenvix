module case_2050000212(input clk, rst, input [1:0] we, f, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, input [31:0] d, output [31:0] q, output [31:0] so, output [7:0] ko, output [2:0] lo);
 logic [31:0] m [8];
 logic [31:0] s;
 logic [1:0][3:0] k;
 logic [2:0] l;
 for (genvar p=0;p<2;p++) begin: g0 wire [31:0] h = wd[p] ^ d; if (p == 1) begin always_ff @(posedge clk) begin m[wa[p]] <= s; s <= s; m[wa[p]] <= d; end end else begin always_ff @(posedge clk) begin s <= wd[p]; m[wa[p]] <= wd[p]; end end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
