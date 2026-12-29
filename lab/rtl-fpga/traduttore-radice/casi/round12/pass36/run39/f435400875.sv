//C clk=2
module case_435400875(input clk, input signed [30:0] a, input [7:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic signed [32:0] v0; 
always_comb case (c) 0: v0 = ({b, a} % (a <= a[19:19])); 1: v0 = ((32'h1 | b) >> 31'(b)); 2: v0 = {4{^(b)}}; 3: v0 = {c[c +: 8], (b[(c + 1) +: 2] / 2'sh3)}; default: v0 = ((a + 65'(a[c])) | ({3{b}} >> a)); endcase
logic signed [32:0] v1; 
always_ff @(posedge clk) v1 <= ((v0 ? a[27:12] : 64'shffffffffffffffff) == ({a[(c + 1) +: 2], a[c]} <<< b[5:2]));
assign o0 = ($signed((b[a[2:0] -: 8] ** c[4:0])) ? (~&(70'h3fffffffffffffffff) ? 4'((b <<< c)) : ((c ? v1 : a[25:11]) ~^ (a & a[c +: 1]))) : ((31'(2'sh3) && &(b[c +: 1])) % 70'h0));
always_ff @(posedge clk) o1 <= ({(31'sh1f <<< 65), v0} | &(4'((b[0] / 2'h3))));
assign o2 = $signed((31'((c[47:37] == b)) - ((v1[0] - 33'sh1) != {4{v0}})));
assign o3 = -($signed(v0[5:0]));
endmodule
