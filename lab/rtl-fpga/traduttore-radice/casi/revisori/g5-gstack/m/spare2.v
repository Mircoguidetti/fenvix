module q(input clk, input rst_n, input [7:0] x, output reg [7:0] y, output [7:0] z);
parameter EN = 0;
reg [7:0] sp;
always @(posedge clk or negedge rst_n) if (!rst_n) y <= 0; else y <= x;
always @(posedge clk or negedge rst_n) if (!rst_n) sp <= 0; else if (EN) sp <= x;
assign z = sp ^ y;
endmodule
