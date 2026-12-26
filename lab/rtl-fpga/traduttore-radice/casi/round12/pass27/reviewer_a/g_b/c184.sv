//C clk=2
module c184(input clk, input signed [30:0] a0, input [8:0] a1, input [2:0] a2, input signed [4:0] a3, input signed [69:0] a4, input signed [14:0] a5, output logic [16:0] o0, output logic signed [99:0] o1, output logic signed [69:0] o2, output logic [1:0] o3, output logic [39:0] o4, output logic signed [1:0] o5, output logic [7:0] o6);
wire signed [31:0] w0 = a4 ^ a4;
wire signed [99:0] w1 = a1 >> a2;
wire signed [95:0] w2 = a4 * a0;
always_comb case ({w0, a5}) 64'd2: o0 = ((a0 - a3) << w0); w1: o0 = {w2, a2}; default: o0 = ((2 + a0) ^ (w2 ** 2)); endcase
wire [2:0] t4; assign t4 = {<<{a2}};
always_comb case ((a1 & a0)) 2: o1 = ((&a5 ? w0 : a2) | (a0 << a0)); a3: o1 = (w2 >= a0); default: o1 = $signed({a5, w1}); endcase
wire [69:0] t6; assign t6 = {<<38{a4}};
always_ff @(posedge clk) o2 <= (w1 ** w2);
wire [8:0] t8; assign t8 = {<<8{a1}};
always_comb if (((a4 <= a5) & (a1 ? w1 : 64'h8000000000000000))) o3 = ((-1 ** 2) - (&w0 ? w1 : a3)); else o3 = ((a5 - a2) * {a5, a3});
assign o4 = ($signed(^(a4)) << ((a1 <<< a1) && (a5 >>> a2)));
wire [2:0] t11; assign t11 = {<<{a2}};
always_ff @(posedge clk) o5 <= ($countones(a2) > ($signed(w0) - $countones(a2)));
always_comb case ({3{a4}}) 1: o6 = ((64'h8000000000000000 * a2) & {w0, a2}); w2: o6 = {4{a3}}; default: o6 = 63'((a3 & a2)); endcase
endmodule
