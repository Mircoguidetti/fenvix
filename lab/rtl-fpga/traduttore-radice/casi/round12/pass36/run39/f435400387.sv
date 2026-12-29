//C clk=2
module case_435400387(input clk, input signed [30:0] a, input signed [15:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic [64:0] v0; 
always_comb case (c) 0: v0 = ((c[3 +: 8] ? 70'hc00e5610a5fa5de1a : c) << c[1:0]); 1: v0 = (c ? 64'(b) : (b[15:8] ? 1'sh1 : 32'h1)); default: v0 = !(65'({64'h387292af2770e5b6, a})); endcase
assign o0 = b;
always_ff @(posedge clk) o1 <= {c, (((b[12:12] - c[58:29]) >>> c[1:0]) | ((b >>> 64) < (a ? b : 2'h2)))};
assign o2 = {2{c}};
assign o3 = {(((32'sh0 + 16'sh8000) << c) ~^ ~^(-(a[a[2:0] -: 2]))), (((v0[c +: 8] << 32) + (b >> v0[(c + 1) +: 2])) + $signed(c))};
endmodule
