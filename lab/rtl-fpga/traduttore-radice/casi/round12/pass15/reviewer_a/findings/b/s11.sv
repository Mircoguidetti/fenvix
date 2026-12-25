module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; logic [3:0] c; always_ff @(posedge clk) begin c<=c+1; m[c] <= d; end assign o=m[p]; endmodule
