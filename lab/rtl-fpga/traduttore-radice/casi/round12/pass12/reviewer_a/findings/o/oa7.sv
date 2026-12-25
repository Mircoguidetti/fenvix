module oa7(input clk, input [3:0] d, output reg [6:0] seg, output reg [15:0] dec, output [3:0] g);
 always @* begin case (d) 0: seg = 7'h3f; 1: seg = 7'h06; 2: seg = 7'h5b; 3: seg = 7'h4f; 4: seg = 7'h66; 5: seg = 7'h6d; 6: seg = 7'h7d; 7: seg = 7'h07; 8: seg = 7'h7f; 9: seg = 7'h6f; default: seg = 7'bx; endcase end
 always @(posedge clk) begin dec <= 0; dec[d] <= 1; end genvar gi; generate for (gi = 0; gi < 3; gi = gi + 1) begin : gg assign g[gi] = d[gi+1] ^ d[gi]; end endgenerate assign g[3] = d[3];
endmodule
