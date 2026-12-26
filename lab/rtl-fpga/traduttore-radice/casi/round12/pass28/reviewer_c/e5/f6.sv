









module f6(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2:-1]; always_ff @(posedge clk) begin m <= '{-1: a, 2: ~a, default: 8'd7}; end assign o = {m[-1], m[2]}; endmodule






