module t(input clk, input [3:0][3:0] d, output logic [7:0] o);
 logic [3:0] m [8]; logic [4:0] n;
 always_comb begin m = '{default:0}; n = 1; for (int i=0;i<4;i++) begin m[n] = d[i]; n = n + 5; end end
 always_comb begin o=0; for (int i=0;i<8;i++) o ^= {m[i],4'(i)} + 8'(m[i]*i); end
endmodule
