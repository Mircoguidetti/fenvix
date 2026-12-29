module a04(input clk, input rst, input en, input te, input [1:0] sel, input [31:0] d, input [3:0] be, input [4:0] wa, ra, input we, output logic [31:0] q, output logic [31:0] q2, output logic [15:0] cnt);
 logic l; always_latch if (!clk) l = en | te; wire g = clk & l;
 logic [3:0][7:0] m [0:23]; 
 always_ff @(posedge g) begin if (we) for (int i = 0; i < 4; i++) if (be[i]) m[wa][i] <= d[8*i +: 8]; q <= m[ra]; end
 always_ff @(posedge g or posedge rst) if (rst) cnt <= 0; else cnt <= cnt + 16'(we);
 always_ff @(posedge clk) q2 <= sel[0] ? {<<8{q}} : {<<{q}} ^ {16'(sel), cnt};
endmodule
