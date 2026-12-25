// the order of processes with = in modules with escaped names equal to paths
module o2(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] \s.t ; 
 always @(posedge clk) \s.t = a + 1;
 always @(posedge clk) y <= \s.t ;
 sb s(clk, a, z);
endmodule
module sb(input clk, input [7:0] a, output logic [7:0] z); logic [7:0] t; always @(posedge clk) z <= t; always @(posedge clk) t = a - 1; endmodule
