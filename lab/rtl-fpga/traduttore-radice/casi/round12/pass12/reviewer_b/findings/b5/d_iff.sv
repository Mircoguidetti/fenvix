//T d_iff
module d_iff(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_ff @(posedge clk iff s) y<=a; always_ff @(posedge clk iff (a[0]) or negedge rst_n) if (!rst_n) z<=0; else z<=z+b;
endmodule
