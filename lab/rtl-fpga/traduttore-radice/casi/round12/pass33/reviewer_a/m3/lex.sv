module t(input clk, input [23:0] pa, pb, input [15:0] ta, tb, input va, vb, output logic ga); always_comb ga = va && (!vb || pa > pb || pa == pb && ta < tb); endmodule
