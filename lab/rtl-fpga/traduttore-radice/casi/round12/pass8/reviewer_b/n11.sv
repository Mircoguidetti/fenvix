module t(input clk, input [7:0] f, input [6:0] x, output logic [7:0] u,u2,u3, output logic r);
 always_comb begin u=8'h0f & ((f<<4)|f); u2=8'h0f&(f|(f<<4)); u3=8'h0f&((f<<4)|(f<<5)); r = 15'h0100 > 15'(x); end
endmodule
