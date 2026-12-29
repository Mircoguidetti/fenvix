module cs #(parameter W=6)(input [W-1:0] a, b, output [W-1:0] lo, hi); assign {lo, hi} = a < b ? {a, b} : {b, a}; endmodule
module t(input clk, input [3:0][5:0] x, output logic [3:0][5:0] y, output logic [5:0] med); logic [5:0] s [0:3][0:3]; assign {s[0][3], s[0][2], s[0][1], s[0][0]} = x;
 for (genvar k=0;k<3;k++) begin : st if (k == 1) begin cs a(s[k][0], s[k][3], s[k+1][0], s[k+1][3]), b(s[k][1], s[k][2], s[k+1][1], s[k+1][2]); end else begin cs a(s[k][0], s[k][1], s[k+1][0], s[k+1][1]), b(s[k][2], s[k][3], s[k+1][2], s[k+1][3]); end end
 always_ff @(posedge clk) begin y <= {s[3][3], s[3][2], s[3][1], s[3][0]}; med <= 6'(({1'b0, s[3][1]} + s[3][2]) >> 1); end
endmodule
