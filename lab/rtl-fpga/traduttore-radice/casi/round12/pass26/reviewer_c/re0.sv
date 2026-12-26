module re0(input clk, input signed [32:0] a, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [63:0] b = 64'h3;
wire signed [6:0] c = 7'h7f;
logic [32:0] v0; 
always_ff @(posedge clk) v0 <= {1{({b, a[c]} + -(b[c]))}};
wire [32:0] v1; 
assign v1 = (((a[27:27] >>> 31) / (v0 ? 2'sh2 : b)) << c);
logic [32:0] v2; 
always_ff @(posedge clk) v2 <= (&(v1) ? ((v0 < 64'h8000000000000000) - 33'(v1)) : {{c[6:2], v1}, $unsigned(c[(c + 1) +: 2])});
wire [63:0] v3; 
assign v3 = 0;
assign o0 = 0;
always_ff @(posedge clk) o1 <= $signed((({2{1'sh1}} % (70'sh0 <<< c)) > (v0 & (v1[0] ? v2 : v0))));
assign o2 = 0;
assign o3 = 0;
endmodule

