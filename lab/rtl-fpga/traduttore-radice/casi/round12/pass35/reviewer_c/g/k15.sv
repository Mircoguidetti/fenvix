module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] m[2:0]; always_ff @(posedge clk) begin foreach (m[i]) m[i] <= (i == 0) ? a : m[i-1]; end assign y = m[2]; endmodule
