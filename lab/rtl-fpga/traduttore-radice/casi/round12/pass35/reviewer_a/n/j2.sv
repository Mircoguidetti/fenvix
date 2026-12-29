module t(input [31:0] v, input [2:0] s, output y); wire [31:1] d=v[31:1]; assign y=s==0 ? 1'b0 : d[s*3'd3]; endmodule
