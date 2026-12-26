module t(input [7:0] a, input signed [7:0] x, output reg [7:0] q);
always_comb case (a) 8'd1: q = x >>> 1; 8'd2: q = {x[7], x[7:1]}; default: q = (x + 8'sd1) >>> 1; endcase
endmodule
