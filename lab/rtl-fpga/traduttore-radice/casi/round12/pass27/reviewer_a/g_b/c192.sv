//C clk=2
module c192(input clk, input [99:0] a0, input signed [99:0] a1, input signed [39:0] a2, input [47:0] a3, input signed [7:0] a4, input signed [16:0] a5, output logic [4:0] o0, output logic [15:0] o1, output logic signed [63:0] o2, output logic [30:0] o3, output logic [1:0] o4, output logic signed [127:0] o5, output logic [7:0] o6);
wire [7:0] w0 = a4 ^ a4;
wire signed [127:0] w1 = a4 * a0;
wire [6:0] w2 = a3 * w1;
wire [39:0] t3; assign t3 = {<<16{a2}};
wire [99:0] t4; assign t4 = {<<2{a1}};
always_comb case ({a0, a4}) 0: o0 = ((1'b1 ^ -8'sd3) * {2{a1}}); w0: o0 = t4; default: o0 = ((40'd7 ^ a5) >>> a3); endcase
assign o1 = $countones(a2);
always_comb if ({a3, a0}) o2 = ((a5 >= a0) + 15'(w1)); else o2 = 65'((a5 - a0));
wire [6:0] t8; assign t8 = {<<4{w2}};
always_comb if (((64'h8000000000000000 << 1'b1) | (1 * w2))) o3 = $countones(a5); else o3 = (|w0 ? (w2 - w2) : (w1 >>> 36));
wire [47:0] t10; assign t10 = {<<32{a3}};
always_comb if (((-1 && a5) >> a4)) o4 = (t10 <<< w2); else o4 = -((a2 << 32'hffffffff));
wire [6:0] t12; assign t12 = {<<42{w2}};
wire [99:0] t13; assign t13 = {<<16{a1}};
always_ff @(posedge clk) o5 <= (2 ** a4);
assign o6 = ($signed(a1[60:11]) != ((a5 << a2) * 32'(a3)));
endmodule
