// top=t
module t(input clk, en, input [7:0] p, output logic [7:0] q, r); logic [7:0] l0[640]; always_ff @(posedge clk) if (en) begin l0[0]<=p; for (int i=1;i<640;i++) l0[i]<=l0[i-1]; end assign q=l0[640-1]; assign r=l0[3]; endmodule
