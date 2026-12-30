module r35(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] m [2]; always_ff @(posedge clk) begin m <= '{a, b}; y <= m[0] ^ {m[1][0+:4], m[1][7-:4]}; end endmodule
