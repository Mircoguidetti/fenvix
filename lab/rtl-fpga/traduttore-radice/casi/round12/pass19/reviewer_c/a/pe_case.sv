module t(input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'hA5;
always_comb case (w[11:4]) 8'h0a: q = d; default: q = ~d; endcase
endmodule
