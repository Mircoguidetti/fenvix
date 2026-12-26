module x4(input clk, ck2, wr, rd, input [7:0] a, output logic [7:0] q, r, s);
logic [7:0] m[16]; logic [4:0] wp, rp, wg, rg, w1, w2, r1, r2; 
always_ff @(posedge clk) begin if (wr) begin m[wp[3:0]] <= a; wp <= wp + 1; wg <= (wp + 1) ^ ((wp + 1) >> 1); end r1 <= rg; r2 <= r1; end
always_ff @(posedge ck2) begin if (rd && w2 != rg) begin q <= m[rp[3:0]]; rp <= rp + 1; rg <= (rp + 1) ^ ((rp + 1) >> 1); end w1 <= wg; w2 <= w1; end
assign r = {3'b0, wp} ; assign s = {w2 == rg, 2'b0, r2};
endmodule
