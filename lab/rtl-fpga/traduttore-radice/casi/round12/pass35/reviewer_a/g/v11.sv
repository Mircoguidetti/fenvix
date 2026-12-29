module t(input [31:0] v, input signed [3:0] n, output [3:0] y); if(1) begin:g assign y=v[n+(1-3)+:4]; end endmodule
