module o1(input clk, input [7:0] a, b, output logic [7:0] q [4], output logic [7:0] r);
logic [7:0] m [8]; always_ff @(posedge clk) begin m[0:6] <= m[1:7]; m[7] <= a; end assign q = m[2:5]; assign r = m[b[2:0]];
endmodule
