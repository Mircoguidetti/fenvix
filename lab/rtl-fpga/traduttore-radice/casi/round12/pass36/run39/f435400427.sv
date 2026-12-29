//C clk=2
module case_435400427(input clk, input signed [7:0] a, input [32:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [0:0] v0; 
assign v0 = (((32'sh5f7d3b19 % c[(c * 3) +: 8]) + {4{a}}) | {2{(b[3 +: 2] + a)}});
logic signed [0:0] v1; 
always_ff @(posedge clk) v1 <= (v0[0] & {(8'sh48 ^ a[c -: 1]), v0});
logic [7:0] v2; 
always_comb case (a) 0: v2 = 8'h1; 1: v2 = ((a % v0) > (16'h0 | 1'h1)); 2: v2 = $signed(~^(b)); 3: v2 = (v1[b[1:0]] >>> c); 4: v2 = (~(v1[0]) <<< c); default: v2 = (({8'shff, v0} << c[1:0]) >> {(v0[0] <<< c), {3{v0[0]}}}); endcase
assign o0 = 8'((64'h1 / {33'(16'h0), v1}));
always_ff @(posedge clk) o1 <= ({{v0, c}, ~(65'sh2248b2d24a248e27)} ? ((2'h0 ? v2 : (v0 ? v2[b[1:0]] : b[(c * 3) +: 8])) + ((2 ** 0) + $signed(v0))) : c);
assign o2 = a;
assign o3 = (c <= (((c[53:35] + v1[c]) >= ~^(v2[7])) / (1'(v1) - (v1[0] >> c))));
endmodule
