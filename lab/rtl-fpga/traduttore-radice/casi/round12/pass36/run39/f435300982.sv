//C clk=2
module case_435300982(input clk, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire signed [30:0] a = 31'h3;
wire [31:0] b = 32'h0;
wire [31:0] v0; 
assign v0 = ((^(65'sh1ffffffffffffffff) ** 0) % 64'h8e59a74c980f406c);
wire signed [0:0] v1; 
assign v1 = ({1{(a % a)}} === !(~&(c[47:47])));
wire signed [119:0] v2; 
assign v2 = (b[25:16] <<< (4'(v0) - (1'h1 ? 8'shff : b)));
assign o0 = ((c / c) * (v2 / ((v1 | v2) * (65'sh10000000000000000 >> c[1:0]))));
always_ff @(posedge clk) o1 <= {(31'((a[c -: 8] ~^ b[c])) - ^(8'(65'sh141ef791867ce7ba3))), ((c[57:40] ? v2[92:86] : v1) ? 64'((a / v1[0])) : (v2 ? $signed(v0[(c * 3) -: 32]) : ^(b)))};
assign o2 = (v1 >> c);
assign o3 = (((4'(v0) >= $unsigned(c)) >> c[1:0]) || {4{(c[63:57] ? c[3 -: 33] : v2[c +: 1])}});
endmodule
