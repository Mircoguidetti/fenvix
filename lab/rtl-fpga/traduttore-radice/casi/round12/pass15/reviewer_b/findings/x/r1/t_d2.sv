module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d2(input clk, input ck2, req, output logic s, r); always_ff @(posedge clk) s <= req; always_ff @(posedge ck2) r <= s; cv: cover property (@(posedge clk) req ##1 req); endmodule
