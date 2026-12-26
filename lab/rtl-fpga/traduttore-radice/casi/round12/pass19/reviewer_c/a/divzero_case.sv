module t(input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'h0;
always_comb case (w % w) 8'd0: q = d; default: q = ~d; endcase
endmodule
