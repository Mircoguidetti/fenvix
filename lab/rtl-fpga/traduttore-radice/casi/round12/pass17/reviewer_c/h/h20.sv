module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] r [2]; always_ff @(posedge clk) begin r <= '{d, r[0]}; end assign o = r[1]; endmodule
