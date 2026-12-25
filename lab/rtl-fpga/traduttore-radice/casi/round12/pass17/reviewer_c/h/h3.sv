module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] sh [4]; always_ff @(posedge clk) begin sh[0] <= d; sh[1:3] <= sh[0:2]; end assign o = sh[3]; endmodule
