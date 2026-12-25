module t(input clk, input [3:0] a, output logic [3:0] y); logic s [2]; always_ff @(posedge clk) begin s = '{0, a[0]}; s[1] = 0; end always_ff @(posedge s[1]) y <= y + 1; endmodule
