module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) begin : o integer i; q = 0; for (i=0;i<4;i=i+1) begin : inn if (a[i]) disable inn; if (b[i]) disable o; q = q + 1; end end assign w=q;
endmodule
