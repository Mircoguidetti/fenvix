//C clk=2
module case_485400094(input clk, input signed [30:0] a, input signed [127:0] b, input signed [0:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
logic signed [7:0] v0; 
always_comb case (a)  default: v0 = {$signed((16'shffff ? b[88:84] : c)), ^(&(16'sh6edd))}; endcase
wire [32:0] v1; 
assign v1 = $unsigned(((33'h21 / b[a[2:0] +: 1]) / (33'h21 / b[a[2:0] +: 1])));
logic signed [0:0] v2; 
always_ff @(posedge clk) v2 <= v0;
assign o0 = b;
always_ff @(posedge clk) o1 <= 8'(b[93:62]);
assign o2 = {2{($unsigned(v2[0]) | ((70'h200000000000000000 || 70'h3190dbe74431ac369a) <<< c))}};
assign o3 = ({((v1 % a) <= (2'h1 == b[123:114])), ((b[c +: 33] === v0[4:0]) < 33'(16'sh1))} ^ (((v2 <<< 32) >= (65'h41 > v2)) / 70'sh1));
endmodule
