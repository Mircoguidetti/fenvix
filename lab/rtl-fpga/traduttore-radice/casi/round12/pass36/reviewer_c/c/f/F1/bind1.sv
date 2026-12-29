module chk(input clk, input [7:0] q); reg [7:0] l; always @(posedge clk) l <= q; endmodule
module dut(input clk, input [7:0] d, output reg [7:0] q); always @(posedge clk) q <= d; endmodule
bind dut chk u_chk(.clk(clk), .q(q));
module t(input clk, input [7:0] d, output [7:0] q); dut u(.*); endmodule
