//C clk=2
module case_365400725(input clk, input [99:0] a, input signed [7:0] b, input [4:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic signed [64:0] v0; 
always_comb case (a) 0: v0 = ($signed(a) + (16'shffff | 8'h0)); 1: v0 = {(31'h1f <<< a), (70'h1 ** 0)}; 2: v0 = 8'((31'sh40000000 ~^ 70'h8d8a662846426cdc2)); 3: v0 = {3{(b[a[2:0] -: 8] / 1'sh1)}}; 4: v0 = (a[c] ? {b, b} : (a || a)); default: v0 = ~(({1{b}} ~^ {1'h1, 1'h1})); endcase
wire signed [64:0] v1; 
assign v1 = a;
wire [0:0] v2; 
assign v2 = 16'h9507;
logic [63:0] v3; 
always_ff @(posedge clk) v3 <= ((2 ** c) <<< 1);
assign o0 = a;
always_ff @(posedge clk) o1 <= v1[a[2:0] +: 8];
assign o2 = (1'((v1[c -: 33] == (v2[c] + c))) - (-({3{65'sh18bc5bd51b6c35fd2}}) & ((c[3:2] ~^ v3) - (v0 ? v2 : v2[0]))));
assign o3 = !(70'h200000000000000000);
endmodule
