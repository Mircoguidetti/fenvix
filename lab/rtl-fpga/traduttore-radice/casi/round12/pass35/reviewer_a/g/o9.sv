module t(input [16:1] v, input signed [3:0] s, output y); if (1) begin:g assign y=v[(s&4'sd6)+s]; end endmodule
