module t(input [1:0] a, output [3:0] q);
localparam logic [0:3] K = '{1, 0, 0, 0};
assign q = K ^ {2'b0, a};
endmodule
