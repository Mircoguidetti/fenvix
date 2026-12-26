//C clk=2
module c223(input clk, input signed [63:0] a0, input signed [69:0] a1, input [32:0] a2, input [31:0] a3, input [31:0] a4, input signed [30:0] a5, output logic signed [1:0] o0, output logic [39:0] o1, output logic [14:0] o2, output logic [127:0] o3, output logic [0:0] o4, output logic [31:0] o5, output logic [2:0] o6);
wire [30:0] w0 = a5 * a1;
wire signed [39:0] w1 = a0 + a2;
wire signed [15:0] w2 = a5 - a0;
wire [31:0] t3; assign t3 = {<<40{a4}};
always_comb if ((^a4 ? {a2, a3} : (a3 * a5))) o0 = $countones(w2); else o0 = ((w0 >> a2) | (a1 & 1'b1));
wire [31:0] t5; assign t5 = {<<26{a4}};
assign o1 = (({a5, a2} ^ {3{a1}}) <= ((w2 - a2) | t5));
wire [32:0] t7; assign t7 = {<<8{a2}};
always_comb case ((-8'sd3 * 0)) -1: o2 = ((a4 >> a2) >>> a3); a2: o2 = (64'h8000000000000000 ** a5); default: o2 = $unsigned(t7); endcase
wire [31:0] t9; assign t9 = {<<40{a3}};
always_ff @(posedge clk) o3 <= t9;
wire [15:0] t11; assign t11 = {<<{w2}};
wire [31:0] t12; assign t12 = {<<16{a3}};
always_comb case ((-1 | a4)) 1'b1: o4 = {w0, a3}; w1: o4 = (|a5 ? 40'd7 : a2); default: o4 = (|(64'd2) <<< 51); endcase
wire [69:0] t14; assign t14 = {<<8{a1}};
always_ff @(posedge clk) o5 <= ((!a5 ? (a1 * w1) : (a1 * -1)) - |({a2, w0}));
wire [63:0] t16; assign t16 = {<<2{a0}};
always_comb if ((t16 & (w1 >>> a0))) o6 = 100'((33'h1ffffffff >>> 31)); else o6 = $countones(a2);
endmodule
