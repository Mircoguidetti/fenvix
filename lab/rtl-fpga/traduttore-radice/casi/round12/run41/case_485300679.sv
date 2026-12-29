//C clk=2
module case_485300679(input clk, input z, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [7:0] a = 8'h1;
wire [7:0] b = 8'hff;
wire [6:0] c = 7'h7f;
logic [64:0] v0; 
always_ff @(posedge clk) v0 <= $signed(({4{c}} <<< (65'h0 << c[6:1])));
wire [119:0] v1; 
assign v1 = !(|($signed(c[4:2])));
logic signed [119:0] v2; 
always_comb case (a) 0: v2 = (8'sha0 ? {2{v0}} : (b || a[(c * 3) -: 8])); 1: v2 = {(2'sh1 << 65), (33'h21 > a)}; 2: v2 = $signed((v0 / c)); default: v2 = (c[(c * 3) +: 8] <<< $signed((65'sh1 & v0))); endcase
wire signed [7:0] v3; 
assign v3 = (~&({4{v0[0]}}) - ((c[a[2:0] -: 8] ? v0 : a) >> c));
assign o0 = ~&({$signed((v0[0] >= v1[106:22])), ((70'h46 % 1'sh1) % (70'h46 % 1'sh1))});
always_ff @(posedge clk) o1 <= (1'($signed(33'h21)) ? &((8'sh0 ? (b[0] / b[0]) : v2)) : 64'({4{v0}}));
assign o2 = (4'(((c[4:3] ** 0) === (v2[112:22] && b))) - (~^({1{c[3:1]}}) ^ {2{(a >> v0)}}));
assign o3 = (($unsigned({v3, v0[c -: 8]}) >= v0) / 2'sh2);
endmodule
