module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'h0;
always @(posedge clk) if ((w / w) == 8'd1) q <= d; else q <= ~d;
endmodule
