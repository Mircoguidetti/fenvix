module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_ff @(posedge clk) begin int k; k = p; m[k-1] <= d; end assign o=m[p]; endmodule
