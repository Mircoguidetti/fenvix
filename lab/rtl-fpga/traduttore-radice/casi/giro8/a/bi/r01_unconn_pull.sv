`unconnected_drive pull1
module c(input clk, input en, input [3:0] a, output reg [3:0] y); always @(posedge clk) if (en) y <= a; endmodule
module r01_unconn_pull(input clk, input [3:0] a, output [3:0] q); c u(.clk(clk), .en(), .a(a), .y(q)); endmodule
`nounconnected_drive
