//C clk=2
module case_435400562(input clk, input signed [94:0] a, input [127:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic [119:0] v0; 
always_ff @(posedge clk) v0 <= ({$signed(b), $unsigned(c[c +: 1])} * |((33'sh100000000 ? 1'h1 : a)));
assign o0 = ((((v0[a[2:0] +: 8] ? 16'sh8000 : 32'h9a69684f) > 16'h0) % $unsigned(33'(a[(c * 3) -: 1]))) * $signed(({1{a}} & {3{a}})));
always_ff @(posedge clk) o1 <= v0;
assign o2 = ((($unsigned(c[60:59]) + (v0 ? v0[3 +: 33] : b[c])) ** c[4:0]) / 33'sh1);
assign o3 = (((33'h21 > (v0 >> 65)) >>> b[127:85]) | &(((a << c[1:0]) || (v0 % 31'sh1))));
endmodule
