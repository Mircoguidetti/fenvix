module hh3(input clk, en, input [7:0] a, output logic [7:0] y, z); logic [1:0] r; initial begin r[0] = 0; r[1] <= 1; end
 always_ff @(posedge clk) begin r[0] <= en; z <= r; end assign y = r; endmodule
