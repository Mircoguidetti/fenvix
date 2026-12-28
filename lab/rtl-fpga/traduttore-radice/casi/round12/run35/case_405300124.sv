//C clk=2
module case_405300124(input clk, input signed [30:0] a, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [7:0] b = 8'h2f;
wire [7:0] c = 8'hff;
logic [119:0] v0; 
always_comb case (c) 0: v0 = ({b[6:0], b[(c * 3) +: 8]} != (b ? a : b[5:3])); 1: v0 = (b | 65'(b)); 2: v0 = 1'(~(b)); 3: v0 = (-(65'h217cd01c971b66ac) ** c); 4: v0 = {3{(b[1:0] != a)}}; default: v0 = ~^(b); endcase
wire signed [64:0] v1; 
assign v1 = (c[6:0] ~^ ((2'h1 >> 32) - 1'h1));
logic [0:0] v2; 
always_comb case (b) 0: v2 = (~&(b) < (v1 <= b)); 1: v2 = c[5:5]; 2: v2 = a[c +: 1]; 3: v2 = (90'(c) === (v1 ? c[6:4] : c[3 -: 1])); 4: v2 = ((2'sh1 % 70'h1) - (1'h0 + a)); 5: v2 = 4'({2{b[(c * 3) -: 8]}}); default: v2 = ((2'sh0 - v1) ? v1 : ((33'sh1 * a) - (32'sh80000000 - v0))); endcase
assign o0 = $unsigned((a & (2 ** 2)));
always_ff @(posedge clk) o1 <= ({((c ? 70'sh3fffffffffffffffff : a[30]) >>> c), {{v0, c[c +: 8]}, (b / b)}} >>> 65);
assign o2 = ~^((((70'sh200000000000000000 < c) / 16'sh0) * $signed((a[27:15] <<< c))));
assign o3 = $unsigned(b);
endmodule
