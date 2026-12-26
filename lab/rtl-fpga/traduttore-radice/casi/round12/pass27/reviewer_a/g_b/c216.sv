//C clk=2
module c216(input clk, input [62:0] a0, input signed [30:0] a1, input [39:0] a2, input signed [0:0] a3, input signed [7:0] a4, input [69:0] a5, output logic [95:0] o0, output logic signed [30:0] o1, output logic [8:0] o2, output logic signed [32:0] o3, output logic [8:0] o4, output logic [0:0] o5, output logic [95:0] o6);
wire [14:0] w0 = a4 ^ a5;
wire signed [47:0] w1 = a5 ^ a2;
wire signed [39:0] w2 = a1 * w0;
always_comb if (a1[1:0]) o0 = ((-8'sd3 * -1) <= (0 ** $unsigned(a2))); else o0 = ((a1 ? w0 : 64'd2) << (3 ^ w0));
wire [0:0] t4; assign t4 = {<<8{a3}};
always_comb if ({2{a5}}) o1 = 70'(t4); else o1 = ((a5 == 2) >>> a3);
always_ff @(posedge clk) o2 <= (((a5 | a2) == (-8'sd3 <= a5)) | $unsigned((a5 & a5)));
always_comb case ((33'h1ffffffff != 64'd2)) 40'd7: o3 = w1[41:12]; w0: o3 = (!w2 ? a4 : a2); default: o3 = ({a1, a1} && (32'hffffffff - a4)); endcase
wire [39:0] t8; assign t8 = {<<4{w2}};
always_comb if ({w2, w1}) o4 = (2 ** 3); else o4 = ((a1 ** 2) * (&w0 ? a5 : a2));
wire [39:0] t10; assign t10 = {<<64{a2}};
assign o5 = $countones(a1);
wire [0:0] t12; assign t12 = {<<40{a3}};
wire [39:0] t13; assign t13 = {<<4{w2}};
always_ff @(posedge clk) o6 <= (((a5 | a0) ** a3) >>> 33);
endmodule
