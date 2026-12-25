module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_ff @(posedge clk) begin automatic int k = p; k = k + 1; m[k] <= d; end assign o=m[p]; endmodule
