module case_2050000118(input clk, rst, input [3:0] we, f, input [3:0][0:0] be, input [3:0][1:0] wa, input [3:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [15:0] ko, output [1:0] lo);
 logic [3:0][7:0] m;
 logic [7:0] s;
 logic [3:0][3:0] k;
 logic [1:0] l;
 for (genvar p=3;p>=0;p--) begin: g0 always_ff @(posedge clk) begin s <= s; end end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
