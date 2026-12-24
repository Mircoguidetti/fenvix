module f17_const_sys(input clk, input [7:0] a, output reg [7:0] q); localparam P = 8'b1x10; always @(posedge clk) q <= a + $countones(P) + $onehot(8'd8) + $isunknown(P) + $clog2(9) + $clog2(P);
endmodule
