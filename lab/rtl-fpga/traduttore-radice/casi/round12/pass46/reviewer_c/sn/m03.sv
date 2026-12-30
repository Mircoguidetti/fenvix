module m03(input clk, input [31:0] v, output logic [31:0] y, output logic [5:0] n); // bit tricks
always_ff @(posedge clk) begin y <= v & (~v + 1) | {<<{v & 32'hff}}; n <= $clog2(v) ; end endmodule
