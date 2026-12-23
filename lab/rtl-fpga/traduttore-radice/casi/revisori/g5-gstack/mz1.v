module q(input clk, input rst, input we, input [2:0] a, input [2:0] b, input [7:0] d, output [7:0] y);
reg [7:0] m [0:7]; integer i;
always @(posedge clk) if (rst) begin for (i=0;i<8;i=i+1) m[i] <= 0; end else if (we) m[a] <= d;
assign y = m[b];
endmodule
