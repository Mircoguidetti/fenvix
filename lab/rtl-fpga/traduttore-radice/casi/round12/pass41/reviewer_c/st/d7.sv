module d7(input clk, input v, input [7:0] d, output logic [7:0] q, output logic e); logic [7:0] m [$]; always_ff @(posedge clk) begin q <= d; e <= v; end endmodule
