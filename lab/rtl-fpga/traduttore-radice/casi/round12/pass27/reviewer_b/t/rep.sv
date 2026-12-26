module t(input [15:0] a, input [2:0] n, output logic [15:0] y);
always_comb begin y = 1; repeat (n) y = y << 1; end
endmodule
