// top=t
module t(input clk, en, input [7:0] p, output logic [7:0] q, r); logic [7:0] l0[66]; always_ff @(posedge clk) if (p==8'h77) l0<='{default:'0}; else if (en) begin l0[0]<=p; for (int i=1;i<66;i++) l0[i]<=l0[i-1]; end assign q=l0[65]; assign r=l0[3]; endmodule
