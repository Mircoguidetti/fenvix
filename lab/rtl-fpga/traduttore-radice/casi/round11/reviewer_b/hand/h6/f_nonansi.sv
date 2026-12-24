//C clk=2
module f_nonansi(clk, .bus({hi, lo}), q, rst); input clk, rst; input [3:0] hi, lo; output [7:0] q; reg [7:0] q; always @(posedge clk or posedge rst) if (rst) q <= 0; else q <= {lo, hi}; endmodule
