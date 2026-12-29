module t(input [0:31] v, input [2:0] s, output y); if (1) begin:g assign y=v[(s+5'd3)+(s&3'd6)]; end endmodule
