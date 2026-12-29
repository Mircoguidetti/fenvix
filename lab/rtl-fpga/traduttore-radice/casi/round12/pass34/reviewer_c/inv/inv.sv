module t(input clk, we, input [3:0] a, input [7:0] d, output [7:0] q);
wire nclk = ~clk;
reg [7:0] m [0:15];
always @(posedge nclk) if (we) m[a] <= d;
assign q = m[a];
endmodule
