//C clk=2
module c2022(input clk, input signed [4:0] a0, input [8:0] a1, input [127:0] a2, input [31:0] a3, input signed [7:0] a4, input signed [64:0] a5, output logic signed [14:0] o0, output logic [16:0] o1, output logic signed [69:0] o2, output logic [8:0] o3, output logic [8:0] o4, output logic [7:0] o5, output logic [14:0] o6);
wire [32:0] w0 = a4 ^ a4;
wire signed [31:0] w1 = a1 ^ a5;
wire signed [8:0] w2 = a4 ^ a4;
always_ff @(posedge clk) o0 <= ((&a4 ? (a3 - a3) : $signed(a0)) * {a5, w2});
assign o1 = (((w1 == a3) | (32'hffffffff + a1)) == ((a5 << w2) <<< w2));
always_comb case ($countones(a3)) 40'd7: o2 = 48'((w2 != a4)); a3: o2 = (a4 <= a5); default: o2 = ((a4 + w0) && $unsigned(33'h1ffffffff)); endcase
assign o3 = (((3 << a0) | (w1 & a4)) ^ 7'($unsigned(a2)));
assign o4 = (^((a0 > a3)) <= $unsigned((a0 >>> a4)));
always_ff @(posedge clk) o5 <= $unsigned({a3, w2});
always_ff @(posedge clk) o6 <= (((a1 ** 2) != (a3 >> a4)) * ((a3 << a4) | (!a4 ? w0 : a0)));
endmodule
