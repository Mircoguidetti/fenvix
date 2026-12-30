module case_2050000143(input clk, rst, input [2:0] we, f, input [2:0][0:0] be, input [2:0][1:0] wa, input [2:0][7:0] wd, input [1:0] ra, input [7:0] d, output [7:0] q, output [7:0] so, output [11:0] ko, output [1:0] lo);
 logic [7:0] m [4];
 logic [7:0] s;
 logic [2:0][3:0] k;
 logic [1:0] l;
 logic [1:0] ua [3]; logic [7:0] ud [3]; always_comb for (int i=0;i<3;i++) begin ua[i] = wa[i]; ud[i] = wd[2-i]; end
 for (genvar p=0;p<3;p++) begin: g0 always_ff @(posedge clk) begin s <= (d + 8'(p)); end end
 assign q = m[ra]; assign so = s; assign ko = k; assign lo = l;
endmodule
