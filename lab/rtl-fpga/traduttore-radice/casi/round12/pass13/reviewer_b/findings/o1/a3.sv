module a3s(input clk, input rst, input [3:0] a, output logic [3:0] q); parameter D=0; always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; time t; initial t = $time; endmodule
module a3(input clk, input [3:0] a, output [3:0] q); a3s u(clk, 1'b0, a, q); endmodule
