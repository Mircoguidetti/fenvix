//C clk=2
module case_435400882(input clk, input signed [30:0] a, input [7:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic [32:0] v0; 
always_comb case (c) 0: v0 = (70'sh46 ? (a[30] ? a : a) : 8'(a)); 1: v0 = ~((a[c +: 8] >>> c)); 2: v0 = (c ? (b || b) : {c[52:40], a[(c * 3) -: 31]}); 3: v0 = (^(31'h0) + {c[c], a[28:10]}); 4: v0 = b; default: v0 = ((a[20:12] <<< 16'h8000) ? ((c ? a : c) - ~^(a[b[1:0]])) : $unsigned((a[3:2] & a))); endcase
logic [63:0] v1; 
always_comb case (a) 0: v1 = (!(c[63:59]) - (b[0] - 33'sh100000000)); 1: v1 = (a[(c + 1) -: 31] ? (b / b) : (b <<< c)); 2: v1 = ((a + a[c -: 31]) - b[(c * 3) +: 8]); 3: v1 = ((b < b) / b[(c * 3) -: 2]); default: v1 = ~^((|(a) <<< c)); endcase
logic signed [63:0] v2; 
always_comb case (a) 0: v2 = {1{(a[a[2:0] +: 2] > b[c])}}; 1: v2 = c; 2: v2 = (^(b) < $signed(b[a[2:0] +: 1])); default: v2 = $unsigned(((c - c[41:13]) >= (v1 + v0))); endcase
logic [119:0] v3; 
always_comb case (a) 0: v3 = $signed(-(a)); default: v3 = (31'(c) + (b[7] & ^(a[(c + 1) -: 1]))); endcase
assign o0 = ((b < (v3 ? &(c) : 33'sh1ffffffff)) >= &(((a ? v1 : a[29:28]) & (a % a))));
always_ff @(posedge clk) o1 <= {2{((b - v0[20:14]) ? a[3 +: 2] : b[4:1])}};
assign o2 = (^(1'h1) + $signed(((32'sh20 << v0) << c[1:0])));
assign o3 = (($unsigned({4{v0[30:25]}}) << ^((a % v3[107:87]))) - {$unsigned(64'(v2)), {$unsigned(a), (c[0] < c[c +: 8])}});
endmodule
