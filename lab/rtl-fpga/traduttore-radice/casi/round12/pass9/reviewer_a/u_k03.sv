module t(input clk, input [63:0] a, b, input [2:0] f3, input [7:0] d, output logic [7:0] y);
 wire [64:0] s = {1'b0,a} - {1'b0,b}; wire ltu = s[64], eq = s[63:0]==0, lt = (a[63]^b[63]) ? a[63] : ltu;
 logic t0; always_comb case (f3[2:1]) 2'b00: t0 = eq; 2'b10: t0 = lt; 2'b11: t0 = ltu; default: t0 = 0; endcase
 wire br = t0 ^ f3[0]; always_ff @(posedge clk) if (br) y <= d;
endmodule
