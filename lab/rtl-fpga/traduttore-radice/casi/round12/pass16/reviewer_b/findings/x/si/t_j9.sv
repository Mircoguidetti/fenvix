module t_j9(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] s [4]; always_ff @(posedge clk) begin s[1:3] <= s[0:2]; s[0] <= a; end always_comb y = s[0] + s[1] + s[2] + s[3]; endmodule
