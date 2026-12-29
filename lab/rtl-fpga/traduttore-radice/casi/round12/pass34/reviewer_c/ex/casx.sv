module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) casex (a) 4'b1x0z: q <= 1; 4'bz1x0: q <= b; default q <= 9; endcase assign w=q;
endmodule
