//# i10
module t(input clk, input [7:0] a, output logic [7:0] o);
logic [7:0] s, u; initial begin s = 8'h12; u <= s; s = 8'h34; end always_ff @(posedge clk) begin s <= u; u <= a ^ s; end assign o = u; endmodule
