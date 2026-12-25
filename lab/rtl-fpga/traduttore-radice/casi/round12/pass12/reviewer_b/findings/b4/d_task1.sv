//T d_task1
module d_task1(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
task automatic t(input [7:0] p, q, output [7:0] r); r = p / q; endtask always_comb begin t(a,a,y); t(b,b,z); end
endmodule
