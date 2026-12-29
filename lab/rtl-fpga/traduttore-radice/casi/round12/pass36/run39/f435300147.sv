//C clk=2
module case_435300147(input clk, input signed [32:0] b, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [62:0] a = 63'h3f;
wire signed [63:0] c = 64'he849bd7bada446c4;
wire [119:0] v0; 
assign v0 = (1'(2'h3) ? (31'h2a4fc1e3 <= (b + 1'sh1)) : c[c -: 2]);
wire signed [63:0] v1; 
assign v1 = {(b == (b[29:4] || a)), (~&(c[c +: 1]) >> c[1:0])};
logic [63:0] v2; 
always_ff @(posedge clk) v2 <= $signed(c);
logic [63:0] v3; 
always_comb case (c) 0: v3 = ~^(64'(v0)); 1: v3 = ((b ? v2 : c) >>> 33); default: v3 = {2{$unsigned(65'(32'h0))}}; endcase
assign o0 = {4{({c, 8'(v0)} >> c)}};
always_ff @(posedge clk) o1 <= $unsigned(($signed((a ^ v3)) >>> (33'(64'hffffffffffffffff) == 8'(v2))));
assign o2 = ({((c ? v3 : 31'h40000000) * (v3 << c)), (v2 <= (v3[(c * 3) -: 2] != b))} ** c[4:0]);
assign o3 = ({(v3 || b[c]), (v3 * c)} ? v3 : ((33'h18f17f972 + 2'h1) ? (~&(v0[116:115]) >>> (v1 != v1[62:61])) : v2));
endmodule
