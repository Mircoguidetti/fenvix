module r32(input clk, input [3:0] v, output logic [7:0] y, output logic [2:0] f); always_ff @(posedge clk) begin y <= '{8{v[0]}}; f <= 3'(v + 4'd9) >> 1; end endmodule
