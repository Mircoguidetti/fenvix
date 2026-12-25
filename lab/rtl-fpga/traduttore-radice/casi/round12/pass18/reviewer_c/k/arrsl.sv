module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] s [0:3]; always_ff @(posedge clk) begin s[1:3] <= s[0:2]; s[0] <= d; end assign o = s[3]; endmodule
