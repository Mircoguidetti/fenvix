module k07 #(parameter D=128, W=32)(input clk, input [6:0] wp, rp, input we, input [W-1:0] d, input [3:0] be, output logic [W-1:0] o);
 logic [D*W-1:0] m;
 always_ff @(posedge clk) begin if (we) for (int i=0;i<4;i++) if (be[i]) m[wp*W+i*8 +: 8] <= d[i*8 +: 8]; o <= m[rp*W +: W]; end
endmodule
