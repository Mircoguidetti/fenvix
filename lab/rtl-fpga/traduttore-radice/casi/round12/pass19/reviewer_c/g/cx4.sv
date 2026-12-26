module t(input [3:0] a, output reg [1:0] q);
localparam [3:0] K = 4'b1xxx;
always_comb case (a) K: q = 1; 4'b1000: q = 2; default: q = 0; endcase
endmodule
