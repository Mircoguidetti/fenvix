
module x27(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] s [4]; always_ff @(posedge clk) begin s[0] <= a; s[1:3] <= s[0:2]; end assign q = s[3]; assign r = {s[0], s[1], s[2], s[3]};
endmodule
