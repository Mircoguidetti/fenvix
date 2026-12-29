//C clk=2
module case_435400217(input clk, input [7:0] a, input [32:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic signed [119:0] v0; 
always_comb case (a) 0: v0 = ~(2'h2); 1: v0 = !((a ? 2'sh0 : c)); 2: v0 = ((64'sh14305843398298b4 ? b[23:7] : c) / 1'sh1); 3: v0 = ((c ^ 65'h1) || (64'hffffffffffffffff <<< c[1:0])); 4: v0 = {(c[0] ** 2), $signed(a[3:1])}; default: v0 = a; endcase
wire signed [0:0] v1; 
assign v1 = {90'((a[c +: 2] / a[c +: 2])), 31'h1};
wire signed [0:0] v2; 
assign v2 = 90'(90'((v0 % v0)));
logic [119:0] v3; 
always_comb case (a) 0: v3 = 31'h27e2ba95; 1: v3 = (33'sh1 <<< c); 2: v3 = ($unsigned(v1[0]) + (a ^ c[0])); 3: v3 = ((65'sh1ffffffffffffffff | v2) / (v2 ? 33'h0 : 33'h1ffffffff)); 4: v3 = ({2{8'sh80}} | (v2 - 33'sh2d35f770)); 5: v3 = ($signed(b) === (v1[c] / v2[0])); default: v3 = a; endcase
assign o0 = ~&((((a[c +: 2] <= 1'sh0) | -(v1[0])) % 8'sh8));
always_ff @(posedge clk) o1 <= a[0];
assign o2 = (((v0 >>> c) ? ((v3[7:1] | v1) - (2 ** 3)) : ((v0 % 1'sh0) >= (v0 % b[(c * 3) +: 2]))) * ~&({{2{33'h100000000}}, (v3[c -: 2] ? b : v3)}));
assign o3 = (($signed($signed(c[(c * 3) -: 1])) ^ {{3{v0[3 -: 33]}}, (b[32:30] % b[32:30])}) > ~&(!({v2[0], v0})));
endmodule
