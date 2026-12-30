//C clk=2
module case_485400949(input clk, input signed [30:0] a, input signed [0:0] b, input [7:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic [63:0] fnx_m [0:3]; 
always_comb case (b) 0: fnx_m[c[6:5]] = (b[0] ? 1'(a[30:5]) : {c[a[2:0] -: 8], c}); 1: fnx_m[c[6:5]] = (b || (31'sh7fffffff <<< a)); 2: fnx_m[c[6:5]] = (c[5:1] <<< c[1:0]); 3: fnx_m[c[6:5]] = {8'(a[0]), (65'sh492c98b381c9c768 ? c : b)}; 4: fnx_m[c[6:5]] = ((c ? 64'sh0 : a[3 -: 8]) >>> 32'sh80000000); default: fnx_m[c[6:5]] = (!((a[a[2:0] -: 2] != a)) > (1'(b) >= {2{b[c]}})); endcase
wire signed [119:0] v1; 
assign v1 = 8'((33'(b[0]) % c[a[2:0] +: 2]));
logic signed [7:0] v2; 
always_ff @(posedge clk) v2 <= ((a || v1) ? ((v1 ** 0) === (v1[99:79] >> 33)) : ^(|(b[0])));
assign o0 = v1[c +: 33];
always_ff @(posedge clk) o1 <= ($unsigned({2{!(1'sh1)}}) % ($signed(|(fnx_m[c[6:5]])) << 33));
assign o2 = {({(31'sh1 << c[1:0]), (c + a)} / {(31'sh1 << c[1:0]), (c + a)}), ($signed((b >> c[a[2:0] -: 2])) << 64)};
assign o3 = ($signed($unsigned({c[c], b[b[1:0]]})) <= (64'h1 < ({b[0], a[b[1:0]]} + (c << 64))));
endmodule
