module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) case (1) a[0], b[0]: q <= 1; a[1] & b[1]: q <= 2; a[3:2]: q <= 3; default: q<=4; endcase assign w=q;
endmodule
