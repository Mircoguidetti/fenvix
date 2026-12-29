//C clk=2
module c_s_still_0(input clk, input z, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [99:0] a = 100'h389a0837d9485fb53b751deab;
wire signed [127:0] b = 128'h3;
wire signed [63:0] c = 64'h40;
logic signed [32:0] v0; 
always_ff @(posedge clk) v0 <= (c || (2 ** 0));
assign o0 = 33'sh100000000;
always_ff @(posedge clk) o1 <= (33'((a[72:51] | (v0 & c[(c + 1) +: 8]))) >> 33'sh0);
assign o2 = &(~^(70'sh37ff8462dc42eac0a));
assign o3 = (32'sh80000000 ? (a ~^ 2'sh3) : (b[67:57] != 8'h0));
endmodule
