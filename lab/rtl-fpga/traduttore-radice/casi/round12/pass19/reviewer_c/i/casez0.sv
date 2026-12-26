module t(input [7:0] a, output reg [7:0] q);
wire [7:0] z = 0;
always_comb case (8'd5 / z + 8'd3) a: q = 1; default: q = 2; endcase
endmodule
