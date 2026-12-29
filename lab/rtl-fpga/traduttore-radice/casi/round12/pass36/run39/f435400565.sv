//C clk=2
module case_435400565(input clk, input signed [99:0] a, input signed [7:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic [32:0] v0; 
always_ff @(posedge clk) v0 <= (33'(!(c)) / 33'sh1);
logic [32:0] v1; 
always_ff @(posedge clk) v1 <= 90'({3{(b[7:1] <= c[c])}});
wire signed [119:0] v2; 
assign v2 = (((a[0] - a) ~^ (v1 ? c : 2'h1)) + $signed((c >>> 31)));
logic signed [63:0] v3; 
always_comb case (b) 0: v3 = v2[c +: 8]; 1: v3 = $unsigned((v1[0] % v1[0])); 2: v3 = ((v1[12:9] >> 32) + (v0[a[2:0] +: 1] && a)); 3: v3 = ((c[61:61] / b) ** 3); default: v3 = {2{(a << 65)}}; endcase
assign o0 = 1'(2'h3);
always_ff @(posedge clk) o1 <= ~({1{(64'sh1 ? (65'h14d14ae6a8603aca6 / v2) : (v3 + 2'h2))}});
assign o2 = ({($unsigned(8'sh0) <<< c), &(^(v2[108:13]))} + 90'(~^(v1)));
assign o3 = {2{({1{v0}} ? a : -($unsigned(v0[21:14])))}};
endmodule
