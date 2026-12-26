//C clk=2
module c113(input clk, input signed [39:0] a0, input signed [1:0] a1, input [4:0] a2, input signed [6:0] a3, input [69:0] a4, input signed [30:0] a5, output logic [69:0] o0, output logic [95:0] o1, output logic signed [95:0] o2, output logic [99:0] o3, output logic signed [64:0] o4, output logic signed [31:0] o5, output logic [62:0] o6);
wire [39:0] w0 = a0 * a0;
wire signed [14:0] w1 = a0 * a2;
wire signed [39:0] w2 = a4 + w0;
wire [1:0] t3; assign t3 = {<<40{a1}};
wire [6:0] t4; assign t4 = {<<16{a3}};
always_ff @(posedge clk) o0 <= (((a5 & w0) ^ {a3, a3}) < (9'(64'd2) | (w2 ** a2)));
wire [39:0] t6; assign t6 = {<<12{w0}};
always_comb case ((a5 + a4)) 64'd2: o1 = ((40'd7 | 1'b1) * {4{a5}}); a3: o1 = (a5 >>> 54); default: o1 = ((a2 * w0) >>> a5); endcase
wire [69:0] t8; assign t8 = {<<{a4}};
wire [39:0] t9; assign t9 = {<<40{a0}};
always_comb case ((w2 | a0)) 33'h1ffffffff: o2 = (t9 || 15'(32'hffffffff)); a5: o2 = (w0 ^ a3); default: o2 = (2 ** a3); endcase
wire [69:0] t11; assign t11 = {<<16{a4}};
wire [6:0] t12; assign t12 = {<<8{a3}};
always_comb if (((64'd2 + w1) == a2[0:0])) o3 = ((2 ** a5) >>> a2); else o3 = (2 ** $unsigned(a4));
wire [69:0] t14; assign t14 = {<<4{a4}};
assign o4 = ($signed($unsigned(a3)) << 70'((w2 - a4)));
wire [30:0] t16; assign t16 = {<<{a5}};
wire [39:0] t17; assign t17 = {<<2{a0}};
wire [39:0] t18; assign t18 = {<<61{w2}};
always_ff @(posedge clk) o5 <= ((t17 | (a5 || a2)) - (|a5 ? (a5 | a0) : (w2 >>> a1)));
wire [69:0] t20; assign t20 = {<<4{a4}};
wire [30:0] t21; assign t21 = {<<8{a5}};
always_comb if (t20) o6 = (8'(w0) <<< a1); else o6 = ((a4 - w2) >>> (3 <<< a2));
endmodule
