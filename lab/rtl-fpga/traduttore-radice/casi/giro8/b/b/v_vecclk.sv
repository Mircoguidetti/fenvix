module v_vecclk(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
wire [1:0] ck = {2{clk}};
always @(posedge ck[1]) q <= d;
always @(posedge ck[0]) p <= q;
endmodule
