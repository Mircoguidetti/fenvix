module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) casez ({en,a}) 5'b1???1: q <= 1; 5'b0?1?0: q <= 2; 5'b?1???: q<=3; endcase assign w=q;
endmodule
