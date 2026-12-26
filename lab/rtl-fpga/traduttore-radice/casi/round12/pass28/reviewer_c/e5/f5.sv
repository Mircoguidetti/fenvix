







module f5(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [3:0]; logic [7:0] q [0:3]; always_ff @(posedge clk) begin m <= '{a, 1, 2, a + 1}; q <= '{3: a, default: 8'd7}; end assign o = {m[3] ^ q[3], m[0] ^ q[0]}; endmodule








